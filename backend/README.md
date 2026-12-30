# Family Tree Builder — Backend

Express + TypeScript API with JWT auth, bcrypt password hashing, tree/member
CRUD, sharing (viewer/editor), stats, and JSON export/import.

**Database:** SQLite via Node's built-in `node:sqlite` (real SQLite file, WAL
mode, foreign keys on). This was chosen over `better-sqlite3` because it needs
no native compilation/prebuild per Node version, so `npm install` and Docker
builds never fail on a toolchain — while keeping the same SQLite semantics.
Requires **Node >= 22.5** (developed/tested on Node 26; Docker uses Node 24).

## Run

```bash
cd backend
cp .env.example .env        # set JWT_SECRET to a long random string
npm install
npm run build
npm start                   # http://localhost:3000  (GET /health to check)
```

Dev (build + run): `npm run dev` · Tests: `npm test` (builds, then `node --test`)

Docker:

```bash
docker build -t family-tree-backend .
docker run -p 3000:3000 -e JWT_SECRET=<secret> -v ftb-data:/app/data family-tree-backend
```

### Environment

| Variable | Default | Notes |
|---|---|---|
| `PORT` | `3000` | |
| `JWT_SECRET` | `dev-only-change-me` | **Required in production** (`NODE_ENV=production` refuses the default) |
| `DATABASE_PATH` | `./data/family-tree.db` | `:memory:` also works |
| `CORS_ORIGIN` | `*` | Comma-separated allow-list in production |

## API

All bodies/responses are JSON. Authenticated routes need
`Authorization: Bearer <token>` (token from register/login, 7-day expiry).
Errors: `{ "error": { "code": "...", "message": "..." } }` with a matching
HTTP status (400 validation, 401 auth, 403 permission, 404 not found /
not visible to you, 409 conflict, 429 auth rate limit).

| Method & path | Auth / role | Body → Response |
|---|---|---|
| `GET /health` | — | → `{ok:true}` |
| `POST /auth/register` | — | `{name,email,password}` (password ≥ 8) → `201 {token,user}` |
| `POST /auth/login` | — | `{email,password}` → `{token,user}` |
| `GET /auth/me` | user | → `{user}` |
| `GET /trees` | user | → `{trees:[...]}` your one family (owned or joined), at most one |
| `POST /trees` | user | `{name,description?}` → `201 {tree}`; `409 one_family_only` if you already belong to a family |
| `GET /trees/:treeId` | viewer+ | → `{tree}` |
| `PUT /trees/:treeId` | editor+ | `{name?,description?}` → `{tree}` |
| `DELETE /trees/:treeId` | owner | → `{ok:true}` (members/shares cascade) |
| `GET /trees/:treeId/members` | viewer+ | → `{members:[member]}` |
| `POST /trees/:treeId/members` | editor+ | member body → `201 {member}` |
| `GET /trees/:treeId/members/:memberId` | viewer+ | → `{member}` |
| `PUT /trees/:treeId/members/:memberId` | editor+ | partial member body → `{member}` |
| `DELETE /trees/:treeId/members/:memberId` | editor+ | → `{ok:true}` (references scrubbed) |
| `GET /trees/:treeId/stats` | viewer+ | → `{stats:{totalMembers,byGender,living,deceased,generations,roots,withSpouses,earliestBirth,latestBirth}}` |
| `POST /trees/:treeId/share` | owner | `{email,role:"viewer"\|"editor"}` → `201 {share}` (re-sharing updates role; invitee need not be registered yet) |
| `GET /trees/:treeId/share` (alias `/shares`) | owner | → `{shares:[share]}` |
| `DELETE /trees/:treeId/share/:shareId` | owner | → `{ok:true}` |
| `GET /trees/:treeId/export` | viewer+ | → `{version:1,exportedAt,tree,members}` |
| `POST /trees/import` | user | export payload (or `{name,description,members}`) → `201 {tree,members}`; member ids are remapped, relationships preserved |

**Member fields:** `id, treeId, name` (required), `gender`
(`male|female|other|unknown`, default `unknown`), `birthDate`/`deathDate`
(`YYYY-MM-DD` or `null`, death ≥ birth), `notes`, `parentIds` (≤ 2, must be
members of the same tree, cycles rejected), `spouseIds`, `createdAt`, `updatedAt`.

**Permissions:** owner = everything; editor = read + edit tree/members;
viewer = read/export only. Non-members get `404` (tree existence is not leaked).

Example:

```bash
TOKEN=$(curl -s localhost:3000/auth/register -H 'content-type: application/json' \
  -d '{"name":"Adnan","email":"a@example.com","password":"password123"}' | jq -r .token)
curl -s localhost:3000/trees -H "Authorization: Bearer $TOKEN" \
  -H 'content-type: application/json' -d '{"name":"My Family"}'
```

## Layout

```
src/index.ts   entry point (loads .env, listens)
src/app.ts     createApp(): middleware, auth, all routes, validation, permissions
src/db.ts      node:sqlite open + schema (users, trees, members, shares)
tests/api.test.js  node:test + fetch against an ephemeral in-memory-DB server
```

Security notes: helmet headers, CORS allow-list, bcryptjs (cost 10), JWT
expiry, auth rate limiting (100/15 min/IP), 2 MB JSON body limit, parameterized
SQL everywhere, ownership/role checks on every tree route.

## Migrating to Postgres later

The schema is plain relational SQL with UUID text PKs and JSON-text id arrays,
so migration is mechanical:

1. Add `pg` (or Prisma/Drizzle) and replace `src/db.ts` with a `Pool`; keep the
   same table/column names. Change `parent_ids`/`spouse_ids` to `JSONB`
   (or proper join tables `member_parents` / `member_spouses` for referential
   integrity — recommended at scale).
2. Convert `?` placeholders to `$1..$n` and the few synchronous
   `db.prepare(...).get/all/run` calls in `src/app.ts` to `await pool.query(...)`
   (route handlers are already wrapped for async errors).
3. Data move: `GET /trees/:id/export` per tree + `POST /trees/import`, or dump
   SQLite tables to CSV and `COPY` into Postgres (ids/timestamps carry over).
4. Point `DATABASE_URL` at Postgres; drop `DATABASE_PATH`. No API changes needed
   for clients.


## Phase 2: invite codes, privacy, matching
- `POST /trees/:id/invite-codes` (owner) -> `{code}` once, hash stored; role/expiry/maxUses; `GET` list, `DELETE .../:inviteId` revoke.
- `POST /invite-codes/join` `{code, memberId?|profileName?}` join + bind/create profile.
- `PUT /trees/:id/privacy` `{discoverable, hideLiving}` (private + hide-living by default).
- `GET /matching/recommendations?treeId=` possible same person + common ancestor vs discoverable families (living hidden).
- `POST /matching/link-requests`, `GET /matching/link-requests`, `POST /matching/link-requests/:id/accept|reject`, `GET /matching/links`.
- `GET /trees/:id/export.ged` GEDCOM 5.5.1 (living masked for viewers when hideLiving).


## One person, one family

`users.family_tree_id` binds each person to exactly one family (created
or joined by code/share). Creating a second family, joining another by
code, or being shared into another returns `409 one_family_only`.
Ancestors (great-grandfather, great-grandmother, ...) are members added
to the same family. `POST /me/family/leave` with `{confirm:true}`
unbinds: members lose share + profile binding; an owner leaving
deletes the family and unbinds everyone. JSON/GEDCOM imports merge
people into the existing family. Pre-rule databases are migrated on
open: earliest owned (else joined) family is kept, people from other
owned families are merged in, other shares/bindings are dropped, and
unique indexes enforce one owned tree / one share / one bound profile
per user.


## Profile photos and tree connectors

- Upload a real profile photo from gallery, camera, or web file picker in
  the member form / member detail; square-crop with drag + zoom, compressed
  to a 512x512 JPEG. Photos show in tree nodes, member lists, home avatar
  stack and profile detail, with initials as fallback.
- Offline, the compressed photo is stored locally as a data URI. With a
  backend + token configured it uploads to
  `POST /trees/:treeId/members/:memberId/photo` (auth, editor role,
  JPEG/PNG/WebP magic-byte + 1.5 MB validation) and is served from
  `GET /trees/:treeId/members/:memberId/photos/:photoId` by unguessable id.
- Tree connectors use a family-bus layout: gold spouse link between card
  edges, then one orthogonal drop from the couple midpoint to a shared
  horizontal bus, with straight arrow-headed drops into each child.
  Generation labels and a legend explain the lines; the tree fits the
  screen width on open.
