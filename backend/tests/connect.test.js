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
async function makeUser(email, name) {
  const r = await req("POST", "/auth/register", { body: { name: name || email.split("@")[0], email, password: "password123" } });
  assert.equal(r.status, 201, JSON.stringify(r.data));
  return r.data;
}
async function makeTree(token, name) {
  const r = await req("POST", "/trees", { token, body: { name } });
  assert.equal(r.status, 201, JSON.stringify(r.data));
  return r.data.tree;
}
async function addMember(token, treeId, body) {
  const r = await req("POST", `/trees/${treeId}/members`, { token, body });
  assert.equal(r.status, 201, JSON.stringify(r.data));
  return r.data.member;
}

// Two branches sharing a great-grandfather: "father of his grandfather and mine are same".
async function branch(user, treeName, grandfatherName, selfName) {
  const tree = await makeTree(user.token, treeName);
  const ggf = await addMember(user.token, tree.id, { name: "Haji Allah Ditta", gender: "male", birthDate: "1910-01-01", deathDate: "1980-01-01" });
  const gf = await addMember(user.token, tree.id, { name: grandfatherName, gender: "male", birthDate: "1940-01-01", deathDate: "2010-01-01", parentIds: [ggf.id] });
  const father = await addMember(user.token, tree.id, { name: `${selfName} Senior`, gender: "male", birthDate: "1970-01-01", parentIds: [gf.id] });
  const self = await addMember(user.token, tree.id, { name: selfName, gender: "male", birthDate: "2000-01-01", parentIds: [father.id] });
  return { tree, ggf, gf, father, self };
}

test("invite code: generate, join, bind profile, revoke, exhaustion", async () => {
  const owner = await makeUser("code-owner@test.dev", "Owner");
  const cousin = await makeUser("code-cousin@test.dev", "Cousin");
  const tree = await makeTree(owner.token, "Code Family");
  const placeholder = await addMember(owner.token, tree.id, { name: "Cousin Placeholder", gender: "male" });

  const created = await req("POST", `/trees/${tree.id}/invite-codes`, { token: owner.token, body: { role: "editor", maxUses: 1, expiresInDays: 7 } });
  assert.equal(created.status, 201, JSON.stringify(created.data));
  assert.match(created.data.code, /^FTB-[A-Z2-9]{4}-[A-Z2-9]{4}$/);
  const code = created.data.code;

  // list never reveals the plain code again
  const list = await req("GET", `/trees/${tree.id}/invite-codes`, { token: owner.token });
  assert.equal(list.data.invites.length, 1);
  assert.ok(!JSON.stringify(list.data).includes(code));

  // wrong code, then join + bind to existing profile
  assert.equal((await req("POST", "/invite-codes/join", { token: cousin.token, body: { code: "FTB-XXXX-XXXX" } })).status, 404);
  const joined = await req("POST", "/invite-codes/join", { token: cousin.token, body: { code: code.toLowerCase(), memberId: placeholder.id } });
  assert.equal(joined.status, 200, JSON.stringify(joined.data));
  assert.equal(joined.data.role, "editor");
  assert.equal(joined.data.boundMember.id, placeholder.id);
  assert.equal(joined.data.boundMember.linkedUserId, cousin.user.id);
  // cousin can now read the tree
  assert.equal((await req("GET", `/trees/${tree.id}`, { token: cousin.token })).status, 200);

  // code exhausted for a third person
  const third = await makeUser("code-third@test.dev", "Third");
  assert.equal((await req("POST", "/invite-codes/join", { token: third.token, body: { code } })).status, 410);

  // profile already claimed cannot be bound by someone else
  const code2 = (await req("POST", `/trees/${tree.id}/invite-codes`, { token: owner.token, body: {} })).data.code;
  assert.equal((await req("POST", "/invite-codes/join", { token: third.token, body: { code: code2, memberId: placeholder.id } })).status, 409);

  // join creating a fresh bound profile, then revoke stops further joins
  const joined2 = await req("POST", "/invite-codes/join", { token: third.token, body: { code: code2, profileName: "Third Person" } });
  assert.equal(joined2.status, 200, JSON.stringify(joined2.data));
  assert.equal(joined2.data.boundMember.name, "Third Person");
  const invites = (await req("GET", `/trees/${tree.id}/invite-codes`, { token: owner.token })).data.invites;
  const active = invites.find((i) => !i.revoked && i.uses < i.maxUses) || invites[0];
  await req("DELETE", `/trees/${tree.id}/invite-codes/${active.id}`, { token: owner.token });
  const fourth = await makeUser("code-fourth@test.dev", "Fourth");
  const afterRevoke = await req("POST", "/invite-codes/join", { token: fourth.token, body: { code: code2 } });
  assert.ok([404, 410].includes(afterRevoke.status), JSON.stringify(afterRevoke.data));
});

test("matching: common ancestor recommendation + link request accept/reject", async () => {
  const a = await makeUser("branch-a@test.dev", "Adnan");
  const b = await makeUser("branch-b@test.dev", "Bilal");
  const mine = await branch(a, "Ashraf Branch", "Muhammad Sharif", "Adnan Ashraf");
  const theirs = await branch(b, "Sharif Branch", "Ghulam Sharif", "Bilal Sharif");

  // Not discoverable yet -> no recommendations leaking the other family.
  let recs = await req("GET", `/matching/recommendations?treeId=${mine.tree.id}`, { token: a.token });
  assert.equal(recs.status, 200);
  assert.equal(recs.data.recommendations.filter((r) => r.otherMember.treeId === theirs.tree.id).length, 0);

  // Owner opts in to discovery (living stay hidden by default).
  const privacy = await req("PUT", `/trees/${theirs.tree.id}/privacy`, { token: b.token, body: { discoverable: true, hideLiving: true } });
  assert.equal(privacy.data.tree.discoverable, true);
  assert.equal(privacy.data.tree.hideLiving, true);

  recs = await req("GET", `/matching/recommendations?treeId=${mine.tree.id}`, { token: a.token });
  const hit = recs.data.recommendations.find((r) => r.otherMember.id === theirs.ggf.id);
  assert.ok(hit, JSON.stringify(recs.data.recommendations));
  assert.ok(hit.score >= 55);
  assert.equal(hit.otherMember.name, "Haji Allah Ditta");
  assert.equal(hit.otherMember.birthYear, 1910);
  // living people of the other family are never disclosed
  assert.ok(!recs.data.recommendations.some((r) => r.otherMember.id === theirs.self.id));

  // Link request -> duplicate blocked -> target owner accepts -> link recorded.
  const created = await req("POST", "/matching/link-requests", {
    token: a.token,
    body: { sourceTreeId: mine.tree.id, sourceMemberId: mine.ggf.id, targetTreeId: theirs.tree.id, targetMemberId: theirs.ggf.id, kind: "common_ancestor", message: "Same great-grandfather?" },
  });
  assert.equal(created.status, 201, JSON.stringify(created.data));
  const requestId = created.data.request.id;
  assert.equal((await req("POST", "/matching/link-requests", {
    token: a.token,
    body: { sourceTreeId: mine.tree.id, sourceMemberId: mine.ggf.id, targetTreeId: theirs.tree.id, targetMemberId: theirs.ggf.id },
  })).status, 409);

  const inbox = await req("GET", "/matching/link-requests", { token: b.token });
  assert.ok(inbox.data.requests.some((r) => r.id === requestId && r.direction === "incoming"));
  // requester cannot accept their own request
  assert.equal((await req("POST", `/matching/link-requests/${requestId}/accept`, { token: a.token })).status, 404);
  const accepted = await req("POST", `/matching/link-requests/${requestId}/accept`, { token: b.token });
  assert.equal(accepted.status, 200, JSON.stringify(accepted.data));
  assert.equal(accepted.data.request.status, "accepted");
  assert.ok(accepted.data.link.id);
  const links = await req("GET", "/matching/links", { token: a.token });
  assert.ok(links.data.links.some((l) => [l.memberA, l.memberB].includes(mine.ggf.id)));

  // Reject path.
  const second = await req("POST", "/matching/link-requests", {
    token: a.token,
    body: { sourceTreeId: mine.tree.id, sourceMemberId: mine.gf.id, targetTreeId: theirs.tree.id, targetMemberId: theirs.gf.id },
  });
  assert.equal(second.status, 201, JSON.stringify(second.data));
  const rejected = await req("POST", `/matching/link-requests/${second.data.request.id}/reject`, { token: b.token });
  assert.equal(rejected.data.request.status, "rejected");
});

test("privacy: viewer sees living masked; GEDCOM export works", async () => {
  const owner = await makeUser("priv-owner@test.dev", "PrivOwner");
  const viewer = await makeUser("priv-viewer@test.dev", "PrivViewer");
  const tree = await makeTree(owner.token, "Private Family");
  const dad = await addMember(owner.token, tree.id, { name: "Living Dad", gender: "male", birthDate: "1970-05-05", notes: "secret note" });
  await addMember(owner.token, tree.id, { name: "Kid", gender: "other", birthDate: "2001-01-01", parentIds: [dad.id] });
  await req("POST", `/trees/${tree.id}/share`, { token: owner.token, body: { email: viewer.user.email, role: "viewer" } });

  const asViewer = await req("GET", `/trees/${tree.id}/members`, { token: viewer.token });
  const masked = asViewer.data.members.find((m) => m.id === dad.id);
  assert.equal(masked.birthDate, null);
  assert.equal(masked.notes, "");
  assert.equal(masked.privacyMasked, true);
  const asOwner = await req("GET", `/trees/${tree.id}/members`, { token: owner.token });
  assert.equal(asOwner.data.members.find((m) => m.id === dad.id).birthDate, "1970-05-05");

  const ged = await req("GET", `/trees/${tree.id}/export.ged`, { token: owner.token });
  assert.equal(ged.status, 200);
  assert.match(ged.data, /0 HEAD/);
  assert.match(ged.data, /1 NAME Living Dad/);
  assert.match(ged.data, /1 CHIL @I2@/);
  assert.match(ged.data, /0 TRLR/);
});
