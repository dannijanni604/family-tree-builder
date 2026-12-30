const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("fs");
const os = require("os");
const path = require("path");
const { createApp } = require("../dist/app.js");

let server, base;
before(async () => {
  const app = createApp({ dbPath: ":memory:", jwtSecret: "test-secret" });
  await new Promise((r) => { server = app.listen(0, r); });
  base = `http://127.0.0.1:${server.address().port}`;
});
after(() => server.close());

async function req(method, pathName, { token, body } = {}) {
  const res = await fetch(base + pathName, {
    method,
    headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await res.text();
  let data; try { data = JSON.parse(text); } catch { data = text; }
  return { status: res.status, data };
}
async function makeUser(email, name) {
  const r = await req("POST", "/auth/register", { body: { name, email, password: "password123" } });
  assert.equal(r.status, 201, JSON.stringify(r.data));
  assert.equal(r.data.user.familyTreeId, null);
  return r.data;
}

test("one person, one family: create/join/share blocked, ancestors added, leave then switch", async () => {
  const owner = await makeUser("one-owner@test.dev", "Owner");
  const other = await makeUser("one-other@test.dev", "Other");
  const mine = await req("POST", "/trees", { token: owner.token, body: { name: "My Family" } });
  assert.equal(mine.status, 201);
  const treeId = mine.data.tree.id;

  // Second family creation is blocked.
  const second = await req("POST", "/trees", { token: owner.token, body: { name: "Second" } });
  assert.equal(second.status, 409);
  assert.equal(second.data.error.code, "one_family_only");

  // Ancestors go inside the same family: me <- father <- grandfather
  // <- great-grandfather + great-grandmother.
  const add = async (body) => (await req("POST", `/trees/${treeId}/members`, { token: owner.token, body })).data.member;
  const ggf = await add({ name: "Great Grandfather", gender: "male", birthDate: "1910-01-01", deathDate: "1980-01-01" });
  const ggm = await add({ name: "Great Grandmother", gender: "female", birthDate: "1914-01-01", deathDate: "1990-01-01", spouseIds: [ggf.id] });
  const gf = await add({ name: "Grandfather", gender: "male", parentIds: [ggf.id, ggm.id] });
  const father = await add({ name: "Father", gender: "male", parentIds: [gf.id] });
  const mePerson = await add({ name: "Owner", gender: "male", parentIds: [father.id] });
  const stats = await req("GET", `/trees/${treeId}/stats`, { token: owner.token });
  assert.equal(stats.data.stats.generations, 4);
  assert.equal(stats.data.stats.totalMembers, 5);
  assert.ok(mePerson.id);

  // Joining another family by code is blocked and does not consume it.
  const otherTree = (await req("POST", "/trees", { token: other.token, body: { name: "Other Family" } })).data.tree;
  const code = (await req("POST", `/trees/${otherTree.id}/invite-codes`, { token: other.token, body: { maxUses: 1 } })).data.code;
  const join = await req("POST", "/invite-codes/join", { token: owner.token, body: { code, profileName: "Owner" } });
  assert.equal(join.status, 409);
  assert.equal(join.data.error.code, "one_family_only");

  // Being shared into another family is blocked too.
  const share = await req("POST", `/trees/${otherTree.id}/share`, { token: other.token, body: { email: "one-owner@test.dev", role: "editor" } });
  assert.equal(share.status, 409);
  assert.equal(share.data.error.code, "one_family_only");

  // Import merges people into the one family instead of a second one.
  const imported = await req("POST", "/trees/import", {
    token: owner.token,
    body: { tree: { name: "Imported" }, members: [{ id: "x1", name: "Imported Aunt", gender: "female" }] },
  });
  assert.equal(imported.status, 201, JSON.stringify(imported.data));
  assert.equal(imported.data.tree.id, treeId);
  assert.equal(imported.data.mergedIntoExistingFamily, true);
  assert.equal((await req("GET", "/trees", { token: owner.token })).data.trees.length, 1);

  // Leave requires confirmation; owner leaving deletes the family,
  // then the same code can be joined (it was not consumed earlier).
  assert.equal((await req("POST", "/me/family/leave", { token: owner.token, body: {} })).status, 400);
  const left = await req("POST", "/me/family/leave", { token: owner.token, body: { confirm: true } });
  assert.equal(left.status, 200, JSON.stringify(left.data));
  assert.equal(left.data.familyDeleted, true);
  assert.equal((await req("GET", "/trees", { token: owner.token })).data.trees.length, 0);

  const joined = await req("POST", "/invite-codes/join", { token: owner.token, body: { code, profileName: "Owner" } });
  assert.equal(joined.status, 200, JSON.stringify(joined.data));
  assert.equal(joined.data.tree.id, otherTree.id);
  assert.equal(joined.data.boundMember.name, "Owner");

  // Member leaving keeps the family, removes share + binding.
  const left2 = await req("POST", "/me/family/leave", { token: owner.token, body: { confirm: true } });
  assert.equal(left2.data.familyDeleted, false);
  assert.equal((await req("GET", `/trees/${otherTree.id}`, { token: other.token })).status, 200);
  const members = await req("GET", `/trees/${otherTree.id}/members`, { token: other.token });
  assert.equal(members.data.members.find((m) => m.name === "Owner").linkedUserId, null);
});

test("migration: pre-rule database with two owned families merges into one", async () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "ftb-migrate-"));
  const dbPath = path.join(dir, "old.db");
  // Build an old-schema DB by hand (no family_tree_id column).
  const { DatabaseSync } = require("node:sqlite");
  const bcrypt = require("bcryptjs");
  const db = new DatabaseSync(dbPath);
  db.exec(`
    CREATE TABLE users (id TEXT PRIMARY KEY, email TEXT NOT NULL UNIQUE, name TEXT NOT NULL, password_hash TEXT NOT NULL, created_at TEXT NOT NULL);
    CREATE TABLE trees (id TEXT PRIMARY KEY, owner_id TEXT NOT NULL, name TEXT NOT NULL, description TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
    CREATE TABLE members (id TEXT PRIMARY KEY, tree_id TEXT NOT NULL, name TEXT NOT NULL, gender TEXT NOT NULL DEFAULT 'unknown', birth_date TEXT, death_date TEXT, notes TEXT NOT NULL DEFAULT '', parent_ids TEXT NOT NULL DEFAULT '[]', spouse_ids TEXT NOT NULL DEFAULT '[]', created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
    CREATE TABLE shares (id TEXT PRIMARY KEY, tree_id TEXT NOT NULL, email TEXT NOT NULL, user_id TEXT, role TEXT NOT NULL, created_at TEXT NOT NULL, UNIQUE(tree_id, email));
  `);
  const ts = new Date().toISOString();
  db.prepare("INSERT INTO users VALUES (?,?,?,?,?)")
    .run("u1", "mig@test.dev", "Mig", await bcrypt.hash("password123", 10), ts);
  db.prepare("INSERT INTO trees VALUES (?,?,?,?,?,?)").run("t1", "u1", "First", "", ts, ts);
  db.prepare("INSERT INTO trees VALUES (?,?,?,?,?,?)").run("t2", "u1", "Second", "", ts, ts);
  db.prepare("INSERT INTO members (id,tree_id,name,created_at,updated_at) VALUES (?,?,?,?,?)").run("m1", "t1", "In First", ts, ts);
  db.prepare("INSERT INTO members (id,tree_id,name,created_at,updated_at) VALUES (?,?,?,?,?)").run("m2", "t2", "In Second", ts, ts);
  db.close();

  const app = createApp({ dbPath, jwtSecret: "test-secret" });
  const srv = await new Promise((r) => { const s = app.listen(0, () => r(s)); });
  try {
    const b = `http://127.0.0.1:${srv.address().port}`;
    const login = await (await fetch(`${b}/auth/login`, {
      method: "POST", headers: { "content-type": "application/json" },
      body: JSON.stringify({ email: "mig@test.dev", password: "password123" }),
    })).json();
    assert.equal(login.user.familyTreeId, "t1");
    const trees = await (await fetch(`${b}/trees`, { headers: { authorization: `Bearer ${login.token}` } })).json();
    assert.equal(trees.trees.length, 1);
    assert.equal(trees.trees[0].memberCount, 2); // nobody lost in the merge
    const members = await (await fetch(`${b}/trees/t1/members`, { headers: { authorization: `Bearer ${login.token}` } })).json();
    assert.deepEqual(members.members.map((m) => m.name).sort(), ["In First", "In Second"]);
  } finally {
    srv.close();
    fs.rmSync(dir, { recursive: true, force: true });
  }
});
