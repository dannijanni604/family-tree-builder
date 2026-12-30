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
const jpeg = () => {
  const b = Buffer.alloc(300, 7);
  b[0] = 0xff; b[1] = 0xd8; b[2] = 0xff;
  return b.toString("base64");
};

test("albums: upload, viewer download, editors-only hidden, notifications", async () => {
  const owner = (await req("POST", "/auth/register", { body: { name: "Owner", email: "alb-owner@test.dev", password: "password123" } })).data;
  const tree = (await req("POST", "/trees", { token: owner.token, body: { name: "Khan" } })).data.tree;

  const album = (await req("POST", `/trees/${tree.id}/albums`, {
    token: owner.token, body: { title: "Eid 2026", description: "Family" },
  })).data.album;
  assert.equal(album.title, "Eid 2026");
  const secret = (await req("POST", `/trees/${tree.id}/albums`, {
    token: owner.token, body: { title: "Editors only", visibility: "editors" },
  })).data.album;

  const up = await req("POST", `/trees/${tree.id}/albums/${album.id}/photos`, {
    token: owner.token, body: { caption: "Group", mimeType: "image/jpeg", dataBase64: jpeg() },
  });
  assert.equal(up.status, 201, JSON.stringify(up.data));
  const photoId = up.data.photo.id;

  // Viewer joins by share: can see/download family album, not editors'.
  const viewer = (await req("POST", "/auth/register", { body: { name: "Viewer", email: "alb-viewer@test.dev", password: "password123" } })).data;
  await req("POST", `/trees/${tree.id}/share`, { token: owner.token, body: { email: "alb-viewer@test.dev", role: "viewer" } });
  const list = await req("GET", `/trees/${tree.id}/albums`, { token: viewer.token });
  assert.equal(list.data.albums.length, 1);
  assert.equal(list.data.albums[0].photos.length, 1);
  const dl = await req("GET", `/trees/${tree.id}/albums/${album.id}/photos/${photoId}/download`, { token: viewer.token, raw: true });
  assert.equal(dl.status, 200);
  assert.match(dl.headers.get("content-disposition"), /attachment/);
  assert.equal(dl.buf.length, 300);
  const denied = await req("GET", `/trees/${tree.id}/albums/${secret.id}/photos/x/download`, { token: viewer.token });
  assert.equal(denied.status, 404);
  const uploadDenied = await req("POST", `/trees/${tree.id}/albums/${album.id}/photos`, {
    token: viewer.token, body: { mimeType: "image/jpeg", dataBase64: jpeg() },
  });
  assert.equal(uploadDenied.status, 403);

  // Another upload after sharing notifies the viewer (not uploader).
  await req("POST", `/trees/${tree.id}/albums/${album.id}/photos`, {
    token: owner.token, body: { caption: "Second", mimeType: "image/jpeg", dataBase64: jpeg() },
  });
  const notes = await req("GET", "/notifications", { token: viewer.token });
  assert.ok(notes.data.notifications.some((n) => n.kind === "album_photo"));
  await req("POST", "/notifications/read", { token: viewer.token, body: {} });
  const notes2 = await req("GET", "/notifications", { token: viewer.token });
  assert.ok(notes2.data.notifications.every((n) => n.read));

  // New member notifies family.
  await req("POST", `/trees/${tree.id}/members`, { token: owner.token, body: { name: "New Cousin" } });
  const notes3 = await req("GET", "/notifications", { token: viewer.token });
  assert.ok(notes3.data.notifications.some((n) => n.kind === "new_member" && n.memberName === "New Cousin"));
});

test("offline sync: create with client id, LWW conflict, tombstone", async () => {
  const user = (await req("POST", "/auth/register", { body: { name: "Sync", email: "sync@test.dev", password: "password123" } })).data;
  const treeJson = {
    id: "client-tree-1", name: "Sync Family", updatedAt: "2026-12-30T10:00:00.000Z",
    members: [
      { id: "m1", name: "Ayesha", gender: "female", birthDate: "1990-01-03T00:00:00.000", updatedAt: "2026-12-30T10:00:00.000Z" },
      { id: "m2", name: "Gone", gender: "male", updatedAt: "2026-12-29T10:00:00.000Z" },
    ],
    albums: [{ id: "al1", title: "Eid", updatedAt: "2026-12-30T10:00:00.000Z",
      photos: [{ id: "p1", url: "https://example.com/1.jpg", caption: "One" }] }],
    tombstones: {},
  };
  const first = await req("POST", "/trees/client-tree-1/sync", { token: user.token, body: { tree: treeJson, ops: [] } });
  assert.equal(first.status, 200, JSON.stringify(first.data));
  assert.equal(first.data.tree.members.length, 2);
  assert.equal(first.data.tree.albums[0].photos.length, 1);

  // Older edit loses, tombstone deletes m2.
  const older = JSON.parse(JSON.stringify(treeJson));
  older.members[0].name = "Ayesha Old";
  older.members[0].updatedAt = "2026-12-30T09:00:00.000Z";
  older.tombstones = { m2: "2026-12-30T11:00:00.000Z" };
  const second = await req("POST", "/trees/client-tree-1/sync", { token: user.token, body: { tree: older, ops: [{ type: "delete_member", entityId: "m2" }] } });
  assert.equal(second.status, 200, JSON.stringify(second.data));
  assert.equal(second.data.tree.members.length, 1);
  assert.equal(second.data.tree.members[0].name, "Ayesha");
  assert.ok(second.data.conflicts >= 1);

  const full = await req("GET", "/trees/client-tree-1/full", { token: user.token });
  assert.equal(full.data.tree.members[0].birthDate, "1990-01-03");
  assert.ok(full.data.tree.tombstones.m2);
});
