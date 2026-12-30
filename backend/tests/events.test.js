const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { createApp } = require("../dist/app.js");

let server, base;
before(async () => {
  const app = createApp({ dbPath: ":memory:", jwtSecret: "test-secret" });
  await new Promise((r) => { server = app.listen(0, r); });
  base = `http://127.0.0.1:${server.address().port}`;
});
after(() => server.close());

async function req(method, path, { token, body, raw } = {}) {
  const res = await fetch(base + path, {
    method,
    headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (raw) return { status: res.status, headers: res.headers, buf: Buffer.from(await res.arrayBuffer()) };
  const text = await res.text();
  let data; try { data = JSON.parse(text); } catch { data = text; }
  return { status: res.status, data };
}
const jpeg = () => { const b = Buffer.alloc(300, 7); b[0] = 0xff; b[1] = 0xd8; b[2] = 0xff; return b.toString("base64"); };
const mp4 = () => { const b = Buffer.alloc(400, 3); b.write("ftypisom", 4); return b.toString("base64"); };

test("events: create, invite, rsvp, image+video album, download, notify, sync", async () => {
  const owner = (await req("POST", "/auth/register", { body: { name: "Owner", email: "ev-owner@test.dev", password: "password123" } })).data;
  const tree = (await req("POST", "/trees", { token: owner.token, body: { name: "Khan" } })).data.tree;

  const created = await req("POST", `/trees/${tree.id}/events`, {
    token: owner.token,
    body: { title: "Zain Walima", type: "wedding", date: "2027-01-20T19:00:00.000Z",
            place: "Lahore", description: "Whole family", inviteAll: true },
  });
  assert.equal(created.status, 201, JSON.stringify(created.data));
  const event = created.data.event;
  assert.equal(event.type, "wedding");
  assert.equal(event.inviteAll, true);

  // Viewer joins, sees event, RSVPs, downloads media; cannot upload.
  const viewer = (await req("POST", "/auth/register", { body: { name: "Viewer", email: "ev-viewer@test.dev", password: "password123" } })).data;
  await req("POST", `/trees/${tree.id}/share`, { token: owner.token, body: { email: "ev-viewer@test.dev", role: "viewer" } });
  const list = await req("GET", `/trees/${tree.id}/events`, { token: viewer.token });
  assert.equal(list.data.events.length, 1);

  const rsvp = await req("POST", `/trees/${tree.id}/events/${event.id}/rsvp`,
    { token: viewer.token, body: { value: "going" } });
  assert.equal(rsvp.status, 200, JSON.stringify(rsvp.data));
  assert.ok(Object.values(rsvp.data.event.rsvps).includes("going"));
  const badRsvp = await req("POST", `/trees/${tree.id}/events/${event.id}/rsvp`,
    { token: viewer.token, body: { value: "perhaps" } });
  assert.equal(badRsvp.status, 400);

  const img = await req("POST", `/trees/${tree.id}/events/${event.id}/media`, {
    token: owner.token,
    body: { kind: "image", mimeType: "image/jpeg", caption: "stage", dataBase64: jpeg() },
  });
  assert.equal(img.status, 201, JSON.stringify(img.data));
  const vid = await req("POST", `/trees/${tree.id}/events/${event.id}/media`, {
    token: owner.token,
    body: { kind: "video", mimeType: "video/mp4", caption: "entry", dataBase64: mp4() },
  });
  assert.equal(vid.status, 201, JSON.stringify(vid.data));
  assert.equal(vid.data.media.kind, "video");
  const fakeVid = await req("POST", `/trees/${tree.id}/events/${event.id}/media`, {
    token: owner.token,
    body: { kind: "video", mimeType: "video/mp4", dataBase64: jpeg() },
  });
  assert.equal(fakeVid.status, 400);
  const viewerUpload = await req("POST", `/trees/${tree.id}/events/${event.id}/media`, {
    token: viewer.token,
    body: { kind: "image", mimeType: "image/jpeg", dataBase64: jpeg() },
  });
  assert.equal(viewerUpload.status, 403);

  const dl = await req("GET", `/trees/${tree.id}/events/${event.id}/media/${vid.data.media.id}/download`,
    { token: viewer.token, raw: true });
  assert.equal(dl.status, 200);
  assert.match(dl.headers.get("content-type"), /video\/mp4/);
  assert.equal(dl.buf.length, 400);

  const notes = await req("GET", "/notifications", { token: viewer.token });
  assert.ok(notes.data.notifications.some((n) => n.kind === "event_media"));

  // Offline sync pushes a new event + rsvp; full tree returns events.
  const sync = await req("POST", `/trees/${tree.id}/sync`, {
    token: owner.token,
    body: { tree: { id: tree.id, name: "Khan", members: [], albums: [],
      events: [{ id: "offline-event", title: "Eid gathering", type: "gathering",
                 date: "2027-03-20T17:00:00.000Z", place: "Okara", inviteAll: true,
                 invitedMemberIds: [], rsvps: { p1: "going" }, media: [],
                 updatedAt: new Date().toISOString() }],
      tombstones: {} }, ops: [] },
  });
  assert.equal(sync.status, 200, JSON.stringify(sync.data));
  assert.equal(sync.data.tree.events.length, 2);
  const offline = sync.data.tree.events.find((e) => e.id === "offline-event");
  assert.equal(offline.rsvps.p1, "going");

  const del = await req("DELETE", `/trees/${tree.id}/events/${event.id}`, { token: owner.token });
  assert.equal(del.status, 200);
  const after2 = await req("GET", `/trees/${tree.id}/events`, { token: owner.token });
  assert.equal(after2.data.events.length, 1);
});
