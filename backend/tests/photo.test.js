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
  return { status: res.status, data, headers: res.headers };
}

test("profile photo upload stores, serves and links the photo", async () => {
  const reg = await req("POST", "/auth/register", {
    body: { name: "Owner", email: "photo@test.dev", password: "password123" },
  });
  assert.equal(reg.status, 201, JSON.stringify(reg.data));
  const token = reg.data.token;
  const tree = (await req("POST", "/trees", { token, body: { name: "Photos" } })).data.tree;
  const member = (await req("POST", `/trees/${tree.id}/members`, {
    token, body: { name: "Ahmed Khan", gender: "male" },
  })).data.member;

  // Minimal JPEG-looking payload (magic bytes + padding).
  const jpeg = Buffer.concat([
    Buffer.from([0xff, 0xd8, 0xff, 0xe0]),
    Buffer.alloc(500, 7),
    Buffer.from([0xff, 0xd9]),
  ]);
  const up = await req("POST", `/trees/${tree.id}/members/${member.id}/photo`, {
    token,
    body: { mimeType: "image/jpeg", dataBase64: jpeg.toString("base64") },
  });
  assert.equal(up.status, 201, JSON.stringify(up.data));
  assert.match(up.data.url, /\/photos\/[0-9a-f-]{36}$/);

  const served = await fetch(base + up.data.url);
  assert.equal(served.status, 200);
  assert.equal(served.headers.get("content-type"), "image/jpeg");
  assert.equal(Buffer.from(await served.arrayBuffer()).length, jpeg.length);

  const afterMember = (await req("GET", `/trees/${tree.id}/members/${member.id}`, { token })).data.member;
  assert.equal(afterMember.photoUrl, up.data.url);

  // Wrong magic bytes and unauthenticated upload are rejected.
  const bad = await req("POST", `/trees/${tree.id}/members/${member.id}/photo`, {
    token,
    body: { mimeType: "image/png", dataBase64: jpeg.toString("base64") },
  });
  assert.equal(bad.status, 400);
  const anon = await req("POST", `/trees/${tree.id}/members/${member.id}/photo`, {
    body: { mimeType: "image/jpeg", dataBase64: jpeg.toString("base64") },
  });
  assert.equal(anon.status, 401);
});
