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

async function req(method, path, { token, body } = {}) {
  const res = await fetch(base + path, {
    method,
    headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await res.text();
  let data; try { data = JSON.parse(text); } catch { data = text; }
  return { status: res.status, data };
}

test("phase3: media/events/memories, timeline, places, reminders, insights, duplicates+merge, gedcom import, poster", async () => {
  const reg = await req("POST", "/auth/register", { body: { name: "Owner", email: "phase3@test.dev", password: "password123" } });
  assert.equal(reg.status, 201, JSON.stringify(reg.data));
  const token = reg.data.token;
  const tree = (await req("POST", "/trees", { token, body: { name: "Phase3" } })).data.tree;

  const add = async (body) => {
    const r = await req("POST", `/trees/${tree.id}/members`, { token, body });
    assert.equal(r.status, 201, JSON.stringify(r.data));
    return r.data.member;
  };
  const soon = new Date(Date.now() + 3 * 86400000);
  const birth = `1990-${String(soon.getUTCMonth() + 1).padStart(2, "0")}-${String(soon.getUTCDate()).padStart(2, "0")}`;
  const a = await add({ name: "Ahmed Khan", gender: "male", birthDate: birth, birthPlace: "Okara", occupation: "Farmer", photoUrl: "https://example.com/a.jpg" });
  assert.equal(a.birthPlace, "Okara");
  assert.equal(a.photoUrl, "https://example.com/a.jpg");
  const dup = await add({ name: "Ahmed Khan", gender: "male", birthDate: birth });
  const child = await add({ name: "Bilal Khan", gender: "male", parentIds: [dup.id] });

  for (const [kind, body] of [
    ["life_events", { title: "Built home", date: "1985-04-01", place: "Okara" }],
    ["memories", { title: "Courtyard tree", body: "Summer evenings", date: "1990-07-01" }],
    ["media", { url: "https://example.com/family.jpg", caption: "Eid" }],
  ]) {
    const r = await req("POST", `/trees/${tree.id}/members/${a.id}/${kind}`, { token, body });
    assert.equal(r.status, 201, `${kind}: ${JSON.stringify(r.data)}`);
    const list = await req("GET", `/trees/${tree.id}/members/${a.id}/${kind}`, { token });
    assert.equal(list.data.items.length, 1);
  }

  const timeline = await req("GET", `/trees/${tree.id}/timeline`, { token });
  assert.ok(timeline.data.timeline.some((e) => e.kind === "event"));
  assert.ok(timeline.data.timeline.some((e) => e.kind === "memory"));

  const places = await req("GET", `/trees/${tree.id}/places`, { token });
  assert.ok(places.data.places.some((p) => p.place === "Okara" && p.mapUrl.includes("openstreetmap")));

  const reminders = await req("GET", `/trees/${tree.id}/reminders?withinDays=7`, { token });
  assert.ok(reminders.data.reminders.some((r) => r.kind === "birthday" && r.memberId === a.id));

  const insights = await req("GET", `/trees/${tree.id}/insights`, { token });
  assert.equal(insights.data.insights.memories, 1);
  assert.equal(insights.data.insights.surnameCounts.Khan, 3);

  const dupes = await req("GET", `/trees/${tree.id}/duplicates`, { token });
  assert.ok(dupes.data.duplicates.length >= 1);
  const merged = await req("POST", `/trees/${tree.id}/members/${a.id}/merge`, { token, body: { duplicateId: dup.id } });
  assert.equal(merged.status, 200, JSON.stringify(merged.data));
  const members = await req("GET", `/trees/${tree.id}/members`, { token });
  assert.equal(members.data.members.length, 2);
  assert.deepEqual(members.data.members.find((m) => m.id === child.id).parentIds, [a.id]);

  const poster = await req("GET", `/trees/${tree.id}/poster.svg`, { token });
  assert.match(String(poster.data), /<svg/);
  assert.match(String(poster.data), /Ahmed Khan/);

  const ged = [
    "0 HEAD", "1 GEDC", "2 VERS 5.5.1",
    "0 @I1@ INDI", "1 NAME Haji /Ditta/", "1 SEX M", "1 BIRT", "2 DATE 1 JAN 1910", "2 PLAC Okara",
    "0 @I2@ INDI", "1 NAME Fatima /Ditta/", "1 SEX F",
    "0 @I3@ INDI", "1 NAME Son /Ditta/", "1 SEX M",
    "0 @F1@ FAM", "1 HUSB @I1@", "1 WIFE @I2@", "1 MARR", "2 DATE 12 JUN 1935", "1 CHIL @I3@",
    "0 TRLR",
  ].join("\n");
  const imported = await req("POST", "/trees/import-gedcom", { token, body: { gedcom: ged, name: "Imported" } });
  assert.equal(imported.status, 201, JSON.stringify(imported.data));
  // One-family rule: GEDCOM people merge into the existing family.
  assert.equal(imported.data.mergedIntoExistingFamily, true);
  assert.equal(imported.data.members.length, 5);
  const son = imported.data.members.find((m) => m.name === "Son Ditta");
  assert.equal(son.parentIds.length, 2);
  const haji = imported.data.members.find((m) => m.name === "Haji Ditta");
  assert.equal(haji.birthPlace, "Okara");
  assert.equal(haji.marriageDate, "1935-06-12");
});
