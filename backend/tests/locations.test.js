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

test("living locations: opt-in city clusters, privacy masking", async () => {
  const reg = await req("POST", "/auth/register", { body: { name: "Owner", email: "loc@test.dev", password: "password123" } });
  assert.equal(reg.status, 201, JSON.stringify(reg.data));
  const token = reg.data.token;
  const tree = (await req("POST", "/trees", { token, body: { name: "Loc" } })).data.tree;
  const add = async (body) => {
    const r = await req("POST", `/trees/${tree.id}/members`, { token, body });
    assert.equal(r.status, 201, JSON.stringify(r.data));
    return r.data.member;
  };
  const a = await add({ name: "Bilal", gender: "male", livingCity: "Lahore", livingCountry: "Pakistan", showOnMap: true });
  assert.equal(a.livingCity, "Lahore");
  assert.equal(a.showOnMap, true);
  await add({ name: "Ayesha", gender: "female", livingCity: "lahore", livingCountry: "Pakistan", showOnMap: true });
  await add({ name: "Sara", gender: "female", livingCity: "Dubai", livingCountry: "UAE", showOnMap: true });
  const shy = await add({ name: "Shy", gender: "other", livingCity: "Karachi", livingCountry: "Pakistan" });
  assert.equal(shy.showOnMap, false); // opt-in, default off
  await add({ name: "Late", gender: "male", deathDate: "2020-01-01", livingCity: "Lahore", livingCountry: "Pakistan", showOnMap: true });

  const loc = await req("GET", `/trees/${tree.id}/locations`, { token });
  assert.equal(loc.status, 200);
  assert.equal(loc.data.cityCount, 2);
  assert.equal(loc.data.countryCount, 2);
  assert.equal(loc.data.hiddenCount, 1); // Shy; deceased not counted
  const lahore = loc.data.locations.find((g) => g.city === "Lahore");
  assert.equal(lahore.count, 2);
  assert.ok(!JSON.stringify(loc.data).includes("Karachi"));

  // Update keeps fields; turning opt-in on reveals the city.
  const upd = await req("PUT", `/trees/${tree.id}/members/${shy.id}`, {
    token, body: { name: "Shy", gender: "other", livingCity: "Karachi", livingCountry: "Pakistan", showOnMap: true },
  });
  assert.equal(upd.data.member.showOnMap, true);
  const loc2 = await req("GET", `/trees/${tree.id}/locations`, { token });
  assert.equal(loc2.data.cityCount, 3);
  assert.equal(loc2.data.hiddenCount, 0);
});
