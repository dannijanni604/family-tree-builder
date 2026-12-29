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
  const data = await res.json().catch(() => ({}));
  return { status: res.status, data, headers: res.headers };
}
async function makeUser(email) {
  const r = await req("POST", "/auth/register", { body: { name: email.split("@")[0], email, password: "password123" } });
  assert.equal(r.status, 201, JSON.stringify(r.data));
  return r.data; // {token, user}
}

test("health + security headers", async () => {
  const r = await req("GET", "/health");
  assert.equal(r.status, 200);
  assert.equal(r.data.ok, true);
  assert.ok(r.headers.get("x-content-type-options"));
});

test("auth: register validation, duplicate, login, me", async () => {
  assert.equal((await req("POST", "/auth/register", { body: { name: "X", email: "bad", password: "password123" } })).status, 400);
  assert.equal((await req("POST", "/auth/register", { body: { name: "X", email: "x@test.dev", password: "short" } })).status, 400);
  const alice = await makeUser("alice@test.dev");
  assert.ok(alice.token);
  assert.equal(alice.user.email, "alice@test.dev");
  assert.equal((await req("POST", "/auth/register", { body: { name: "A2", email: "ALICE@test.dev", password: "password123" } })).status, 409);
  assert.equal((await req("POST", "/auth/login", { body: { email: "alice@test.dev", password: "wrong-password" } })).status, 401);
  const login = await req("POST", "/auth/login", { body: { email: "alice@test.dev", password: "password123" } });
  assert.equal(login.status, 200);
  assert.equal((await req("GET", "/auth/me")).status, 401);
  assert.equal((await req("GET", "/auth/me", { token: "garbage" })).status, 401);
  const me = await req("GET", "/auth/me", { token: login.data.token });
  assert.equal(me.data.user.email, "alice@test.dev");
});

test("trees + members CRUD, validation, stats, ownership isolation", async () => {
  const owner = await makeUser("owner@test.dev");
  const stranger = await makeUser("stranger@test.dev");
  assert.equal((await req("POST", "/trees", { body: { name: "NoAuth" } })).status, 401);
  assert.equal((await req("POST", "/trees", { token: owner.token, body: { name: "  " } })).status, 400);

  const created = await req("POST", "/trees", { token: owner.token, body: { name: "Ashraf Family", description: "test" } });
  assert.equal(created.status, 201);
  const treeId = created.data.tree.id;
  assert.equal(created.data.tree.role, "owner");

  // stranger cannot see it
  assert.equal((await req("GET", `/trees/${treeId}`, { token: stranger.token })).status, 404);
  assert.equal((await req("GET", "/trees", { token: stranger.token })).data.trees.length, 0);

  const add = (body) => req("POST", `/trees/${treeId}/members`, { token: owner.token, body });
  const dad = (await add({ name: "Dad", gender: "male", birthDate: "1960-01-01" })).data.member;
  const mum = (await add({ name: "Mum", gender: "female", birthDate: "1962-05-01", spouseIds: [dad.id] })).data.member;
  const kid = (await add({ name: "Kid", gender: "other", birthDate: "1990-03-03", parentIds: [dad.id, mum.id], notes: "hi" })).data.member;
  assert.deepEqual(kid.parentIds, [dad.id, mum.id]);

  // validation failures
  assert.equal((await add({ name: "Bad", gender: "alien" })).status, 400);
  assert.equal((await add({ name: "Bad", birthDate: "1990-02-30" })).status, 400);
  assert.equal((await add({ name: "Bad", birthDate: "2000-01-01", deathDate: "1999-01-01" })).status, 400);
  assert.equal((await add({ name: "Bad", parentIds: ["no-such-id"] })).status, 400);
  // cycle: dad cannot become kid's child
  assert.equal((await req("PUT", `/trees/${treeId}/members/${dad.id}`, { token: owner.token, body: { parentIds: [kid.id] } })).status, 400);

  const list = await req("GET", `/trees/${treeId}/members`, { token: owner.token });
  assert.equal(list.data.members.length, 3);

  const upd = await req("PUT", `/trees/${treeId}/members/${kid.id}`, { token: owner.token, body: { notes: "updated" } });
  assert.equal(upd.data.member.notes, "updated");
  assert.equal(upd.data.member.name, "Kid"); // partial update keeps other fields

  const stats = await req("GET", `/trees/${treeId}/stats`, { token: owner.token });
  assert.equal(stats.data.stats.totalMembers, 3);
  assert.equal(stats.data.stats.byGender.male, 1);
  assert.equal(stats.data.stats.generations, 2);
  assert.equal(stats.data.stats.living, 3);
  assert.equal(stats.data.stats.earliestBirth, "1960-01-01");

  const renamed = await req("PUT", `/trees/${treeId}`, { token: owner.token, body: { name: "Renamed" } });
  assert.equal(renamed.data.tree.name, "Renamed");
  assert.equal(renamed.data.tree.memberCount, 3);

  // deleting a member scrubs references to them
  assert.equal((await req("DELETE", `/trees/${treeId}/members/${mum.id}`, { token: owner.token })).status, 200);
  const kidAfter = await req("GET", `/trees/${treeId}/members/${kid.id}`, { token: owner.token });
  assert.deepEqual(kidAfter.data.member.parentIds, [dad.id]);

  // export -> import roundtrip with remapped ids
  const exported = await req("GET", `/trees/${treeId}/export`, { token: owner.token });
  assert.equal(exported.status, 200);
  assert.equal(exported.data.members.length, 2);
  const importer = await makeUser("importer@test.dev");
  const imported = await req("POST", "/trees/import", { token: importer.token, body: exported.data });
  assert.equal(imported.status, 201, JSON.stringify(imported.data));
  assert.equal(imported.data.tree.name, "Renamed");
  assert.equal(imported.data.members.length, 2);
  const importedKid = imported.data.members.find((m) => m.name === "Kid");
  const importedDad = imported.data.members.find((m) => m.name === "Dad");
  assert.notEqual(importedKid.id, kid.id);
  assert.deepEqual(importedKid.parentIds, [importedDad.id]);

  // invalid import rolls back (no tree created)
  const beforeCount = (await req("GET", "/trees", { token: importer.token })).data.trees.length;
  assert.equal((await req("POST", "/trees/import", { token: importer.token, body: { tree: { name: "Bad" }, members: [{ name: "Ok" }, { gender: "male" }] } })).status, 400);
  assert.equal((await req("GET", "/trees", { token: importer.token })).data.trees.length, beforeCount);

  // delete tree
  assert.equal((await req("DELETE", `/trees/${treeId}`, { token: owner.token })).status, 200);
  assert.equal((await req("GET", `/trees/${treeId}`, { token: owner.token })).status, 404);
});

test("sharing: viewer read-only, editor can write, only owner manages shares/deletes", async () => {
  const owner = await makeUser("sharer@test.dev");
  const viewer = await makeUser("viewer@test.dev");
  const editor = await makeUser("editor@test.dev");
  const treeId = (await req("POST", "/trees", { token: owner.token, body: { name: "Shared" } })).data.tree.id;
  await req("POST", `/trees/${treeId}/members`, { token: owner.token, body: { name: "Root", gender: "female" } });

  assert.equal((await req("POST", `/trees/${treeId}/share`, { token: owner.token, body: { email: "viewer@test.dev", role: "admin" } })).status, 400);
  assert.equal((await req("POST", `/trees/${treeId}/share`, { token: owner.token, body: { email: "sharer@test.dev", role: "viewer" } })).status, 400);
  const s1 = await req("POST", `/trees/${treeId}/share`, { token: owner.token, body: { email: "viewer@test.dev", role: "viewer" } });
  assert.equal(s1.status, 201);
  assert.equal((await req("POST", `/trees/${treeId}/share`, { token: owner.token, body: { email: "editor@test.dev", role: "editor" } })).status, 201);
  // invite someone not yet registered, then they register and gain access
  assert.equal((await req("POST", `/trees/${treeId}/share`, { token: owner.token, body: { email: "future@test.dev", role: "viewer" } })).status, 201);
  const future = await makeUser("future@test.dev");
  assert.equal((await req("GET", `/trees/${treeId}`, { token: future.token })).status, 200);

  const shares = await req("GET", `/trees/${treeId}/share`, { token: owner.token });
  assert.equal(shares.data.shares.length, 3);
  assert.equal((await req("GET", `/trees/${treeId}/shares`, { token: owner.token })).data.shares.length, 3);

  // viewer: read yes, write/share/delete no; tree appears in their list with role
  assert.equal((await req("GET", `/trees/${treeId}/members`, { token: viewer.token })).status, 200);
  assert.equal((await req("GET", `/trees/${treeId}/export`, { token: viewer.token })).status, 200);
  assert.equal((await req("POST", `/trees/${treeId}/members`, { token: viewer.token, body: { name: "Nope" } })).status, 403);
  assert.equal((await req("PUT", `/trees/${treeId}`, { token: viewer.token, body: { name: "Nope" } })).status, 403);
  assert.equal((await req("POST", `/trees/${treeId}/share`, { token: viewer.token, body: { email: "x@test.dev", role: "viewer" } })).status, 403);
  assert.equal((await req("DELETE", `/trees/${treeId}`, { token: viewer.token })).status, 403);
  const viewerTrees = await req("GET", "/trees", { token: viewer.token });
  assert.equal(viewerTrees.data.trees[0].role, "viewer");

  // editor: write yes, delete tree / manage shares no
  assert.equal((await req("POST", `/trees/${treeId}/members`, { token: editor.token, body: { name: "ByEditor" } })).status, 201);
  assert.equal((await req("DELETE", `/trees/${treeId}`, { token: editor.token })).status, 403);
  assert.equal((await req("GET", `/trees/${treeId}/share`, { token: editor.token })).status, 403);

  // re-sharing updates role (viewer -> editor)
  const upgraded = await req("POST", `/trees/${treeId}/share`, { token: owner.token, body: { email: "viewer@test.dev", role: "editor" } });
  assert.equal(upgraded.status, 200);
  assert.equal(upgraded.data.share.role, "editor");
  assert.equal((await req("POST", `/trees/${treeId}/members`, { token: viewer.token, body: { name: "NowAllowed" } })).status, 201);

  // revoke
  const shareId = upgraded.data.share.id;
  assert.equal((await req("DELETE", `/trees/${treeId}/share/${shareId}`, { token: owner.token })).status, 200);
  assert.equal((await req("GET", `/trees/${treeId}`, { token: viewer.token })).status, 404);
});
