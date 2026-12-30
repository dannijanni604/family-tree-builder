import express, { NextFunction, Request, Response } from "express";
import cors from "cors";
import helmet from "helmet";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import crypto from "crypto";
import { openDb, now, Db } from "./db";
import { recommend, MatchMember } from "./matching";

export interface AppOptions {
  dbPath?: string;
  jwtSecret?: string;
  corsOrigin?: string;
}

type Role = "owner" | "editor" | "viewer";
const RANK: Record<Role, number> = { viewer: 1, editor: 2, owner: 3 };
const GENDERS = ["male", "female", "other", "unknown"] as const;

class ApiError extends Error {
  constructor(public status: number, public code: string, message: string) {
    super(message);
  }
}
const bad = (m: string) => new ApiError(400, "validation_error", m);
const notFound = (m = "Not found") => new ApiError(404, "not_found", m);
const forbidden = (m = "Insufficient permission") => new ApiError(403, "forbidden", m);

// ---------- validation helpers ----------
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
function reqString(v: unknown, field: string, max = 200): string {
  if (typeof v !== "string" || !v.trim()) throw bad(`${field} is required`);
  const s = v.trim();
  if (s.length > max) throw bad(`${field} must be at most ${max} characters`);
  return s;
}
function optString(v: unknown, field: string, max = 2000, dflt = ""): string {
  if (v === undefined || v === null) return dflt;
  if (typeof v !== "string") throw bad(`${field} must be a string`);
  if (v.length > max) throw bad(`${field} must be at most ${max} characters`);
  return v;
}
function optDate(v: unknown, field: string): string | null {
  if (v === undefined || v === null || v === "") return null;
  if (typeof v !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(v)) throw bad(`${field} must be YYYY-MM-DD`);
  const d = new Date(v + "T00:00:00Z");
  if (isNaN(d.getTime()) || d.toISOString().slice(0, 10) !== v) throw bad(`${field} is not a valid date`);
  return v;
}
function idArray(v: unknown, field: string): string[] {
  if (v === undefined || v === null) return [];
  if (!Array.isArray(v) || v.some((x) => typeof x !== "string")) throw bad(`${field} must be an array of member ids`);
  return [...new Set(v as string[])];
}
function normGender(v: unknown): string {
  if (v === undefined || v === null || v === "") return "unknown";
  if (typeof v !== "string") throw bad("gender must be a string");
  const g = v.trim().toLowerCase();
  const map: Record<string, string> = { m: "male", f: "female" };
  const out = map[g] ?? g;
  if (!(GENDERS as readonly string[]).includes(out)) throw bad(`gender must be one of ${GENDERS.join(", ")}`);
  return out;
}

// ---------- serializers ----------
const userOut = (u: any) => ({ id: u.id, email: u.email, name: u.name, familyTreeId: u.family_tree_id ?? null, createdAt: u.created_at });
const treeOut = (t: any, role?: Role, memberCount?: number) => ({
  id: t.id, ownerId: t.owner_id, name: t.name, description: t.description,
  discoverable: !!t.discoverable, hideLiving: t.hide_living === undefined ? true : !!t.hide_living,
  createdAt: t.created_at, updatedAt: t.updated_at,
  ...(role ? { role } : {}), ...(memberCount !== undefined ? { memberCount } : {}),
});
const memberOut = (m: any) => ({
  id: m.id, treeId: m.tree_id, name: m.name, gender: m.gender,
  birthDate: m.birth_date, deathDate: m.death_date, notes: m.notes,
  parentIds: JSON.parse(m.parent_ids), spouseIds: JSON.parse(m.spouse_ids),
  linkedUserId: m.linked_user_id ?? null,
  photoUrl: m.photo_url ?? null,
  photoUrls: JSON.parse(m.photo_urls ?? "[]"),
  birthPlace: m.birth_place ?? "", deathPlace: m.death_place ?? "",
  occupation: m.occupation ?? "", marriageDate: m.marriage_date ?? null,
  livingCity: m.living_city ?? "", livingCountry: m.living_country ?? "",
  showOnMap: m.show_on_map === 1,
  createdAt: m.created_at, updatedAt: m.updated_at,
});
const shareOut = (s: any) => ({
  id: s.id, treeId: s.tree_id, email: s.email, userId: s.user_id, role: s.role, createdAt: s.created_at,
});

export function createApp(opts: AppOptions = {}) {
  const db: Db = openDb(opts.dbPath ?? process.env.DATABASE_PATH ?? "./data/family-tree.db");
  const secret = opts.jwtSecret ?? process.env.JWT_SECRET ?? "dev-only-change-me";
  if (secret === "dev-only-change-me" && process.env.NODE_ENV === "production") {
    throw new Error("JWT_SECRET must be set in production");
  }
  const app = express();
  app.disable("x-powered-by");
  app.use(helmet());
  const origins = (opts.corsOrigin ?? process.env.CORS_ORIGIN ?? "*").split(",").map((s) => s.trim());
  app.use(cors({ origin: origins.includes("*") ? true : origins }));
  app.use(express.json({ limit: "40mb" }));

  // tiny in-memory auth rate limit: 100 req / 15 min / IP
  const hits = new Map<string, { n: number; reset: number }>();
  const authLimiter = (req: Request, _res: Response, next: NextFunction) => {
    const key = req.ip ?? "unknown";
    const t = Date.now();
    const h = hits.get(key);
    if (!h || t > h.reset) hits.set(key, { n: 1, reset: t + 15 * 60_000 });
    else if (++h.n > 100) return next(new ApiError(429, "rate_limited", "Too many auth attempts, try later"));
    next();
  };

  const sign = (u: any) => jwt.sign({ sub: u.id, email: u.email }, secret, { expiresIn: "7d" });

  function auth(req: Request, _res: Response, next: NextFunction) {
    const header = req.headers.authorization ?? "";
    const token = header.startsWith("Bearer ") ? header.slice(7) : "";
    if (!token) return next(new ApiError(401, "unauthorized", "Missing Bearer token"));
    try {
      const payload = jwt.verify(token, secret) as any;
      const user = db.prepare("SELECT * FROM users WHERE id = ?").get(payload.sub);
      if (!user) return next(new ApiError(401, "unauthorized", "User no longer exists"));
      (req as any).user = user;
      next();
    } catch {
      next(new ApiError(401, "unauthorized", "Invalid or expired token"));
    }
  }
  const me = (req: Request) => (req as any).user;

  // ---- one person, one family ----
  // A person belongs to exactly one family: the one they created or
  // joined by code/share. Creating or joining another is a 409 until
  // they leave (POST /me/family/leave). Ancestors such as
  // great-grandfather/great-grandmother are added as members of the
  // same family, never as a new family.
  const oneFamily = () => new ApiError(409, "one_family_only",
    "You already belong to a family. One person has one family: add people (including great-grandfather and great-grandmother) to it, or leave it first to create or join a different family.");
  function familyOf(user: any): any | null {
    if (user.family_tree_id) {
      const t = db.prepare("SELECT * FROM trees WHERE id=?").get(user.family_tree_id);
      if (t) return t;
      db.prepare("UPDATE users SET family_tree_id=NULL WHERE id=?").run(user.id);
      user.family_tree_id = null;
    }
    const owned = db.prepare("SELECT * FROM trees WHERE owner_id=? ORDER BY created_at").get(user.id);
    const shared = owned ?? db.prepare(
      "SELECT t.* FROM shares s JOIN trees t ON t.id=s.tree_id WHERE s.user_id=? OR s.email=? ORDER BY s.created_at"
    ).get(user.id, user.email);
    if (shared) bindFamily(user, shared.id);
    return shared ?? null;
  }
  function bindFamily(user: any, treeId: string) {
    db.prepare("UPDATE users SET family_tree_id=? WHERE id=?").run(treeId, user.id);
    user.family_tree_id = treeId;
  }
  function assertNoFamily(user: any, exceptTreeId?: string) {
    const fam = familyOf(user);
    if (fam && fam.id !== exceptTreeId) throw oneFamily();
    return fam;
  }

  // ---------- access control ----------
  function treeAccess(treeId: string, user: any): { tree: any; role: Role } {
    const tree = db.prepare("SELECT * FROM trees WHERE id = ?").get(treeId);
    if (!tree) throw notFound("Tree not found");
    const fam = familyOf(user);
    if (fam && fam.id !== tree.id) throw notFound("Tree not found");
    if (tree.owner_id === user.id) return { tree, role: "owner" };
    const share = db.prepare(
      "SELECT * FROM shares WHERE tree_id = ? AND (user_id = ? OR email = ?)"
    ).get(treeId, user.id, user.email);
    if (!share) throw notFound("Tree not found"); // don't leak existence
    return { tree, role: share.role as Role };
  }
  function requireRole(treeId: string, user: any, min: Role) {
    const access = treeAccess(treeId, user);
    if (RANK[access.role] < RANK[min]) throw forbidden(`Requires ${min} access to this tree`);
    return access;
  }
  const memberCount = (treeId: string) =>
    (db.prepare("SELECT COUNT(*) AS c FROM members WHERE tree_id = ?").get(treeId) as any).c as number;
  const listMembers = (treeId: string) =>
    db.prepare("SELECT * FROM members WHERE tree_id = ? ORDER BY created_at, name").all(treeId);

  function validateMemberBody(body: any, treeId: string, selfId?: string, existing?: any) {
    const name = body.name !== undefined ? reqString(body.name, "name", 200) : existing?.name;
    if (!name) throw bad("name is required");
    const gender = body.gender !== undefined ? normGender(body.gender) : existing?.gender ?? "unknown";
    const birthDate = body.birthDate !== undefined ? optDate(body.birthDate, "birthDate") : existing?.birth_date ?? null;
    const deathDate = body.deathDate !== undefined ? optDate(body.deathDate, "deathDate") : existing?.death_date ?? null;
    if (birthDate && deathDate && deathDate < birthDate) throw bad("deathDate cannot be before birthDate");
    const notes = body.notes !== undefined ? optString(body.notes, "notes", 5000) : existing?.notes ?? "";
    const parentIds = body.parentIds !== undefined ? idArray(body.parentIds, "parentIds")
      : existing ? JSON.parse(existing.parent_ids) : [];
    const spouseIds = body.spouseIds !== undefined ? idArray(body.spouseIds, "spouseIds")
      : existing ? JSON.parse(existing.spouse_ids) : [];
    if (parentIds.length > 2) throw bad("parentIds can contain at most 2 parents");
    if (selfId && (parentIds.includes(selfId) || spouseIds.includes(selfId))) throw bad("A member cannot reference themselves");
    const idsInTree = new Set(listMembers(treeId).map((m: any) => m.id));
    for (const id of [...parentIds, ...spouseIds]) {
      if (!idsInTree.has(id)) throw bad(`Referenced member ${id} is not in this tree`);
    }
    // parent-cycle check: walking up from proposed parents must not reach self
    if (selfId && parentIds.length) {
      const byId = new Map(listMembers(treeId).map((m: any) => [m.id, m]));
      const seen = new Set<string>();
      const stack = [...parentIds];
      while (stack.length) {
        const cur = stack.pop()!;
        if (cur === selfId) throw bad("parentIds would create a cycle");
        if (seen.has(cur)) continue;
        seen.add(cur);
        const row: any = byId.get(cur);
        if (row) stack.push(...JSON.parse(row.parent_ids));
      }
    }
    const photoUrl = body.photoUrl !== undefined ? (body.photoUrl === null ? null : optString(body.photoUrl, "photoUrl", 600000)) : existing?.photo_url ?? null;
    const photoUrls = body.photoUrls !== undefined ? idArray(body.photoUrls, "photoUrls") : existing ? JSON.parse(existing.photo_urls ?? "[]") : [];
    const birthPlace = body.birthPlace !== undefined ? optString(body.birthPlace, "birthPlace", 300) : existing?.birth_place ?? "";
    const deathPlace = body.deathPlace !== undefined ? optString(body.deathPlace, "deathPlace", 300) : existing?.death_place ?? "";
    const occupation = body.occupation !== undefined ? optString(body.occupation, "occupation", 300) : existing?.occupation ?? "";
    const marriageDate = body.marriageDate !== undefined ? optDate(body.marriageDate, "marriageDate") : existing?.marriage_date ?? null;
    // Living location: city + country only, never an exact address.
    // showOnMap is opt-in (default off).
    const livingCity = body.livingCity !== undefined ? optString(body.livingCity, "livingCity", 120) : existing?.living_city ?? "";
    const livingCountry = body.livingCountry !== undefined ? optString(body.livingCountry, "livingCountry", 120) : existing?.living_country ?? "";
    const showOnMap = body.showOnMap !== undefined ? body.showOnMap === true : existing?.show_on_map === 1;
    return { name, gender, birthDate, deathDate, notes, parentIds, spouseIds, photoUrl, photoUrls, birthPlace, deathPlace, occupation, marriageDate, livingCity, livingCountry, showOnMap };
  }

  const wrap = (fn: (req: Request, res: Response) => unknown) =>
    (req: Request, res: Response, next: NextFunction) => {
      Promise.resolve(fn(req, res)).catch(next);
    };

  // ---------- health / auth ----------
  app.get("/health", (_req, res) => res.json({ ok: true, service: "family-tree-builder-backend" }));

  app.post("/auth/register", authLimiter, wrap(async (req, res) => {
    const name = reqString(req.body?.name, "name", 120);
    const email = reqString(req.body?.email, "email", 254).toLowerCase();
    if (!EMAIL_RE.test(email)) throw bad("email is not valid");
    const password = req.body?.password;
    if (typeof password !== "string" || password.length < 8) throw bad("password must be at least 8 characters");
    if (db.prepare("SELECT id FROM users WHERE email = ?").get(email)) {
      throw new ApiError(409, "email_taken", "An account with this email already exists");
    }
    const user = { id: crypto.randomUUID(), email, name, created_at: now() };
    db.prepare("INSERT INTO users (id,email,name,password_hash,created_at) VALUES (?,?,?,?,?)")
      .run(user.id, email, name, await bcrypt.hash(password, 10), user.created_at);
    // Claim at most one pending share: one person, one family. Other
    // pending invites to this email stay unclaimed and grant no access.
    const pending = db.prepare(
      "SELECT * FROM shares WHERE email = ? AND user_id IS NULL ORDER BY created_at"
    ).get(email);
    if (pending) {
      db.prepare("UPDATE shares SET user_id = ? WHERE id = ?").run(user.id, pending.id);
      db.prepare("UPDATE users SET family_tree_id = ? WHERE id = ?").run(pending.tree_id, user.id);
      (user as any).family_tree_id = pending.tree_id;
    }
    res.status(201).json({ token: sign(user), user: userOut(user) });
  }));

  app.post("/auth/login", authLimiter, wrap(async (req, res) => {
    const email = reqString(req.body?.email, "email", 254).toLowerCase();
    const password = req.body?.password;
    if (typeof password !== "string" || !password) throw bad("password is required");
    const user = db.prepare("SELECT * FROM users WHERE email = ?").get(email);
    if (!user || !(await bcrypt.compare(password, user.password_hash))) {
      throw new ApiError(401, "invalid_credentials", "Invalid email or password");
    }
    res.json({ token: sign(user), user: userOut(user) });
  }));

  app.get("/auth/me", auth, (req, res) => res.json({ user: userOut(me(req)) }));

  // ---------- trees ----------
  app.get("/trees", auth, (req, res) => {
    const user = me(req);
    const rows = db.prepare(`
      SELECT t.*, CASE WHEN t.owner_id = ? THEN 'owner' ELSE s.role END AS role,
             (SELECT COUNT(*) FROM members m WHERE m.tree_id = t.id) AS mc
      FROM trees t LEFT JOIN shares s ON s.tree_id = t.id AND (s.user_id = ? OR s.email = ?)
      WHERE t.owner_id = ? OR s.id IS NOT NULL
      GROUP BY t.id ORDER BY t.updated_at DESC`).all(user.id, user.id, user.email, user.id);
    const fam = familyOf(user);
    const mine = fam ? rows.filter((t: any) => t.id === fam.id) : rows.slice(0, 1);
    res.json({ trees: mine.map((t: any) => treeOut(t, t.role, t.mc)) });
  });

  app.post("/trees", auth, wrap((req, res) => {
    assertNoFamily(me(req));
    const name = reqString(req.body?.name, "name", 200);
    const description = optString(req.body?.description, "description", 2000);
    const t = { id: crypto.randomUUID(), owner_id: me(req).id, name, description, created_at: now(), updated_at: now() };
    db.prepare("INSERT INTO trees (id,owner_id,name,description,created_at,updated_at) VALUES (?,?,?,?,?,?)")
      .run(t.id, t.owner_id, t.name, t.description, t.created_at, t.updated_at);
    bindFamily(me(req), t.id);
    res.status(201).json({ tree: treeOut(t, "owner", 0) });
  }));

  // import must be registered before /trees/:treeId
  app.post("/trees/import", auth, wrap((req, res) => {
    const body = req.body ?? {};
    const srcTree = body.tree ?? body;
    const name = reqString(srcTree.name, "tree name", 200);
    const description = optString(srcTree.description, "description", 2000);
    const membersIn = body.members ?? srcTree.members ?? [];
    if (!Array.isArray(membersIn)) throw bad("members must be an array");
    if (membersIn.length > 5000) throw bad("members exceeds 5000 limit");
    // Importing adds people to your one family; it never creates a
    // second family for someone who already belongs to one.
    const existingFam = familyOf(me(req));
    if (existingFam) requireRole(existingFam.id, me(req), "editor");
    const treeId = existingFam ? existingFam.id : crypto.randomUUID();
    const idMap = new Map<string, string>();
    for (const m of membersIn) if (m && typeof m.id === "string") idMap.set(m.id, crypto.randomUUID());
    db.exec("BEGIN");
    try {
      const ts = now();
      if (!existingFam) {
        db.prepare("INSERT INTO trees (id,owner_id,name,description,created_at,updated_at) VALUES (?,?,?,?,?,?)")
          .run(treeId, me(req).id, name, description, ts, ts);
      }
      for (const m of membersIn) {
        if (!m || typeof m !== "object") throw bad("each member must be an object");
        const memberName = reqString(m.name, "member name", 200);
        const gender = normGender(m.gender);
        const birthDate = optDate(m.birthDate, "birthDate");
        const deathDate = optDate(m.deathDate, "deathDate");
        if (birthDate && deathDate && deathDate < birthDate) throw bad(`deathDate before birthDate for ${memberName}`);
        const remap = (v: unknown, f: string) => idArray(v, f).map((id) => idMap.get(id)).filter(Boolean) as string[];
        const id = (typeof m.id === "string" && idMap.get(m.id)) || crypto.randomUUID();
        db.prepare(`INSERT INTO members (id,tree_id,name,gender,birth_date,death_date,notes,parent_ids,spouse_ids,created_at,updated_at)
                    VALUES (?,?,?,?,?,?,?,?,?,?,?)`)
          .run(id, treeId, memberName, gender, birthDate, deathDate, optString(m.notes, "notes", 5000),
               JSON.stringify(remap(m.parentIds, "parentIds")), JSON.stringify(remap(m.spouseIds, "spouseIds")), ts, ts);
      }
      db.exec("COMMIT");
    } catch (e) { db.exec("ROLLBACK"); throw e; }
    if (!existingFam) bindFamily(me(req), treeId);
    const tree = db.prepare("SELECT * FROM trees WHERE id = ?").get(treeId);
    const role = existingFam ? treeAccess(treeId, me(req)).role : "owner";
    res.status(201).json({ tree: treeOut(tree, role, memberCount(treeId)), members: listMembers(treeId).map(memberOut), mergedIntoExistingFamily: !!existingFam });
  }));

  app.get("/trees/:treeId", auth, wrap((req, res) => {
    const { tree, role } = requireRole(req.params.treeId, me(req), "viewer");
    res.json({ tree: treeOut(tree, role, memberCount(tree.id)) });
  }));

  app.put("/trees/:treeId", auth, wrap((req, res) => {
    const { tree, role } = requireRole(req.params.treeId, me(req), "editor");
    const name = req.body?.name !== undefined ? reqString(req.body.name, "name", 200) : tree.name;
    const description = req.body?.description !== undefined ? optString(req.body.description, "description", 2000) : tree.description;
    db.prepare("UPDATE trees SET name=?, description=?, updated_at=? WHERE id=?").run(name, description, now(), tree.id);
    const updated = db.prepare("SELECT * FROM trees WHERE id = ?").get(tree.id);
    res.json({ tree: treeOut(updated, role, memberCount(tree.id)) });
  }));

  app.delete("/trees/:treeId", auth, wrap((req, res) => {
    const { tree } = requireRole(req.params.treeId, me(req), "owner");
    db.prepare("UPDATE users SET family_tree_id=NULL WHERE family_tree_id=?").run(tree.id);
    db.prepare("DELETE FROM trees WHERE id = ?").run(tree.id); // members/shares cascade
    res.json({ ok: true, deletedTreeId: tree.id });
  }));

  // Leave/unbind from your one family. Required before creating or
  // joining a different family. Owners leaving delete the family
  // (everyone bound to it is unbound); members lose their share and
  // profile binding but the family and their person record remain.
  app.post("/me/family/leave", auth, wrap((req, res) => {
    if (req.body?.confirm !== true) throw bad("confirm:true is required to leave your family");
    const user = me(req);
    const fam = familyOf(user);
    if (!fam) throw notFound("You do not belong to a family");
    const wasOwner = fam.owner_id === user.id;
    db.exec("BEGIN");
    try {
      if (wasOwner) {
        db.prepare("UPDATE users SET family_tree_id=NULL WHERE family_tree_id=?").run(fam.id);
        db.prepare("DELETE FROM trees WHERE id=?").run(fam.id);
      } else {
        db.prepare("DELETE FROM shares WHERE tree_id=? AND (user_id=? OR email=?)").run(fam.id, user.id, user.email);
        db.prepare("UPDATE members SET linked_user_id=NULL WHERE tree_id=? AND linked_user_id=?").run(fam.id, user.id);
        db.prepare("UPDATE users SET family_tree_id=NULL WHERE id=?").run(user.id);
      }
      db.exec("COMMIT");
    } catch (e) { db.exec("ROLLBACK"); throw e; }
    user.family_tree_id = null;
    res.json({ ok: true, leftTreeId: fam.id, wasOwner, familyDeleted: wasOwner });
  }));

  // ---------- members ----------
  app.get("/trees/:treeId/members", auth, wrap((req, res) => {
    const { tree, role } = requireRole(req.params.treeId, me(req), "viewer");
    let members = listMembers(req.params.treeId).map(memberOut);
    if (role === "viewer" && tree.hide_living) {
      members = members.map((m: any) => (!m.deathDate && m.linkedUserId !== me(req).id)
        ? { ...m, birthDate: null, notes: "", privacyMasked: true,
            ...(m.showOnMap ? {} : { livingCity: "", livingCountry: "" }) } : m);
    }
    res.json({ members });
  }));

  app.post("/trees/:treeId/members", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const v = validateMemberBody(req.body ?? {}, req.params.treeId);
    const m = { id: crypto.randomUUID(), created_at: now(), updated_at: now() };
    db.prepare(`INSERT INTO members (id,tree_id,name,gender,birth_date,death_date,notes,parent_ids,spouse_ids,photo_url,photo_urls,birth_place,death_place,occupation,marriage_date,living_city,living_country,show_on_map,created_at,updated_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`)
      .run(m.id, req.params.treeId, v.name, v.gender, v.birthDate, v.deathDate, v.notes,
           JSON.stringify(v.parentIds), JSON.stringify(v.spouseIds), v.photoUrl, JSON.stringify(v.photoUrls),
           v.birthPlace, v.deathPlace, v.occupation, v.marriageDate,
           v.livingCity, v.livingCountry, v.showOnMap ? 1 : 0, m.created_at, m.updated_at);
    db.prepare("UPDATE trees SET updated_at=? WHERE id=?").run(now(), req.params.treeId);
    notifyFamily(req.params.treeId, me(req).id, "new_member", v.name, v.name, m.id);
    res.status(201).json({ member: memberOut(db.prepare("SELECT * FROM members WHERE id=?").get(m.id)) });
  }));

  app.get("/trees/:treeId/members/:memberId", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const m = db.prepare("SELECT * FROM members WHERE id=? AND tree_id=?").get(req.params.memberId, req.params.treeId);
    if (!m) throw notFound("Member not found");
    res.json({ member: memberOut(m) });
  }));

  app.put("/trees/:treeId/members/:memberId", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const existing = db.prepare("SELECT * FROM members WHERE id=? AND tree_id=?").get(req.params.memberId, req.params.treeId);
    if (!existing) throw notFound("Member not found");
    const v = validateMemberBody(req.body ?? {}, req.params.treeId, existing.id, existing);
    db.prepare(`UPDATE members SET name=?,gender=?,birth_date=?,death_date=?,notes=?,parent_ids=?,spouse_ids=?,photo_url=?,photo_urls=?,birth_place=?,death_place=?,occupation=?,marriage_date=?,living_city=?,living_country=?,show_on_map=?,updated_at=? WHERE id=?`)
      .run(v.name, v.gender, v.birthDate, v.deathDate, v.notes, JSON.stringify(v.parentIds), JSON.stringify(v.spouseIds),
           v.photoUrl, JSON.stringify(v.photoUrls), v.birthPlace, v.deathPlace, v.occupation, v.marriageDate,
           v.livingCity, v.livingCountry, v.showOnMap ? 1 : 0, now(), existing.id);
    db.prepare("UPDATE trees SET updated_at=? WHERE id=?").run(now(), req.params.treeId);
    res.json({ member: memberOut(db.prepare("SELECT * FROM members WHERE id=?").get(existing.id)) });
  }));

  app.delete("/trees/:treeId/members/:memberId", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const existing = db.prepare("SELECT * FROM members WHERE id=? AND tree_id=?").get(req.params.memberId, req.params.treeId);
    if (!existing) throw notFound("Member not found");
    db.exec("BEGIN");
    try {
      db.prepare("DELETE FROM members WHERE id=?").run(existing.id);
      // scrub dangling references
      for (const m of listMembers(req.params.treeId)) {
        const p = JSON.parse(m.parent_ids).filter((id: string) => id !== existing.id);
        const s = JSON.parse(m.spouse_ids).filter((id: string) => id !== existing.id);
        if (p.length !== JSON.parse(m.parent_ids).length || s.length !== JSON.parse(m.spouse_ids).length) {
          db.prepare("UPDATE members SET parent_ids=?, spouse_ids=?, updated_at=? WHERE id=?")
            .run(JSON.stringify(p), JSON.stringify(s), now(), m.id);
        }
      }
      db.exec("COMMIT");
    } catch (e) { db.exec("ROLLBACK"); throw e; }
    res.json({ ok: true, deletedMemberId: existing.id });
  }));

  // ---------- profile photo upload ----------
  // POST a cropped JPEG/PNG/WebP as base64 JSON. Stored in SQLite and
  // served by unguessable id; the member's photoUrl is updated when
  // the member already exists on the backend.
  app.post("/trees/:treeId/members/:memberId/photo", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const mimeType = reqString(req.body?.mimeType, "mimeType", 60).toLowerCase();
    const dataBase64 = reqString(req.body?.dataBase64, "dataBase64", 2_200_000);
    if (!["image/jpeg", "image/png", "image/webp"].includes(mimeType)) {
      throw bad("mimeType must be image/jpeg, image/png or image/webp");
    }
    let data: Buffer;
    try { data = Buffer.from(dataBase64, "base64"); } catch { throw bad("dataBase64 is not valid base64"); }
    if (data.length < 100) throw bad("photo data is too small");
    if (data.length > 1_500_000) throw bad("photo must be at most 1.5 MB after compression");
    const isJpeg = data[0] === 0xff && data[1] === 0xd8;
    const isPng = data.subarray(0, 8).equals(Buffer.from([137,80,78,71,13,10,26,10]));
    const isWebp = data.subarray(0, 4).toString() === "RIFF" && data.subarray(8, 12).toString() === "WEBP";
    if ((mimeType === "image/jpeg" && !isJpeg) ||
        (mimeType === "image/png" && !isPng) ||
        (mimeType === "image/webp" && !isWebp)) {
      throw bad("photo bytes do not match mimeType");
    }
    const id = crypto.randomUUID();
    db.prepare("INSERT INTO member_photos (id,tree_id,member_id,mime_type,data,created_at) VALUES (?,?,?,?,?,?)")
      .run(id, req.params.treeId, req.params.memberId, mimeType, data, now());
    const url = `/trees/${req.params.treeId}/members/${req.params.memberId}/photos/${id}`;
    const existing = db.prepare("SELECT id FROM members WHERE id=? AND tree_id=?")
      .get(req.params.memberId, req.params.treeId);
    if (existing) {
      db.prepare("UPDATE members SET photo_url=?, updated_at=? WHERE id=?")
        .run(url, now(), req.params.memberId);
    }
    res.status(201).json({ id, url, photoUrl: url, mimeType, bytes: data.length });
  }));

  // Serve an uploaded photo by its unguessable id (image widgets
  // cannot send auth headers). Ids are random UUIDs, never listed.
  app.get("/trees/:treeId/members/:memberId/photos/:photoId", wrap((req, res) => {
    const row = db.prepare(
      "SELECT mime_type, data FROM member_photos WHERE id=? AND tree_id=? AND member_id=?"
    ).get(req.params.photoId, req.params.treeId, req.params.memberId);
    if (!row) throw notFound("Photo not found");
    res.setHeader("Content-Type", row.mime_type);
    res.setHeader("Cache-Control", "public, max-age=31536000, immutable");
    res.setHeader("X-Content-Type-Options", "nosniff");
    res.send(Buffer.from(row.data));
  }));

  // ---------- stats / export ----------
  app.get("/trees/:treeId/stats", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const members = listMembers(req.params.treeId).map(memberOut);
    const byGender: Record<string, number> = { male: 0, female: 0, other: 0, unknown: 0 };
    let living = 0, deceased = 0;
    const births: string[] = [];
    for (const m of members) {
      byGender[m.gender] = (byGender[m.gender] ?? 0) + 1;
      if (m.deathDate) deceased++; else living++;
      if (m.birthDate) births.push(m.birthDate);
    }
    births.sort();
    const byId = new Map<string, any>(members.map((m: any) => [m.id, m]));
    const memo = new Map<string, number>();
    const depth = (id: string, seen: Set<string>): number => {
      if (memo.has(id)) return memo.get(id)!;
      if (seen.has(id)) return 0; // cycle guard
      seen.add(id);
      const parents = (byId.get(id)?.parentIds ?? []).filter((p: string) => byId.has(p));
      const d = parents.length ? 1 + Math.max(...parents.map((p: string) => depth(p, seen))) : 1;
      seen.delete(id); memo.set(id, d); return d;
    };
    const generations = members.length ? Math.max(...members.map((m: any) => depth(m.id, new Set()))) : 0;
    res.json({ stats: {
      treeId: req.params.treeId,
      totalMembers: members.length,
      byGender, living, deceased, generations,
      roots: members.filter((m: any) => !m.parentIds.length).length,
      withSpouses: members.filter((m: any) => m.spouseIds.length).length,
      earliestBirth: births[0] ?? null,
      latestBirth: births[births.length - 1] ?? null,
    }});
  }));

  app.get("/trees/:treeId/export", auth, wrap((req, res) => {
    const { tree } = requireRole(req.params.treeId, me(req), "viewer");
    res.json({
      version: 1, exportedAt: now(),
      tree: { id: tree.id, name: tree.name, description: tree.description, createdAt: tree.created_at, updatedAt: tree.updated_at },
      members: listMembers(tree.id).map(memberOut),
    });
  }));

  // ---------- sharing ----------
  app.post("/trees/:treeId/share", auth, wrap((req, res) => {
    const { tree } = requireRole(req.params.treeId, me(req), "owner");
    const email = reqString(req.body?.email, "email", 254).toLowerCase();
    if (!EMAIL_RE.test(email)) throw bad("email is not valid");
    const role = req.body?.role ?? "viewer";
    if (role !== "viewer" && role !== "editor") throw bad("role must be viewer or editor");
    if (email === me(req).email) throw bad("You already own this tree");
    const invitee = db.prepare("SELECT * FROM users WHERE email = ?").get(email);
    if (invitee) assertNoFamily(invitee, tree.id);
    const pendingElsewhere = db.prepare(
      "SELECT id FROM shares WHERE email=? AND tree_id<>?"
    ).get(email, tree.id);
    if (!invitee && pendingElsewhere) throw oneFamily();
    const existing = db.prepare("SELECT * FROM shares WHERE tree_id=? AND email=?").get(tree.id, email);
    if (existing) {
      db.prepare("UPDATE shares SET role=?, user_id=? WHERE id=?").run(role, invitee?.id ?? existing.user_id, existing.id);
      if (invitee) bindFamily(invitee, tree.id);
      return res.json({ share: shareOut(db.prepare("SELECT * FROM shares WHERE id=?").get(existing.id)) });
    }
    const share = { id: crypto.randomUUID(), created_at: now() };
    db.prepare("INSERT INTO shares (id,tree_id,email,user_id,role,created_at) VALUES (?,?,?,?,?,?)")
      .run(share.id, tree.id, email, invitee?.id ?? null, role, share.created_at);
    if (invitee) bindFamily(invitee, tree.id);
    res.status(201).json({ share: shareOut(db.prepare("SELECT * FROM shares WHERE id=?").get(share.id)) });
  }));

  app.get("/trees/:treeId/share", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "owner");
    const rows = db.prepare("SELECT * FROM shares WHERE tree_id=? ORDER BY created_at").all(req.params.treeId);
    res.json({ shares: rows.map(shareOut) });
  }));
  // alias matching the spec wording "GET shares"
  app.get("/trees/:treeId/shares", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "owner");
    const rows = db.prepare("SELECT * FROM shares WHERE tree_id=? ORDER BY created_at").all(req.params.treeId);
    res.json({ shares: rows.map(shareOut) });
  }));

  app.delete("/trees/:treeId/share/:shareId", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "owner");
    const share = db.prepare("SELECT * FROM shares WHERE id=? AND tree_id=?").get(req.params.shareId, req.params.treeId);
    if (!share) throw notFound("Share not found");
    db.prepare("DELETE FROM shares WHERE id=?").run(share.id);
    res.json({ ok: true, deletedShareId: share.id });
  }));

  // ---------- family invite codes + privacy + matching ----------
  const CODE_ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"; // no 0/O/1/I/L
  const hashCode = (code: string) =>
    crypto.createHash("sha256").update(code.toUpperCase().replace(/[^A-Z0-9]/g, "")).digest("hex");
  function newFamilyCode(): string {
    const pick = () => CODE_ALPHABET[crypto.randomInt(CODE_ALPHABET.length)];
    const part = () => Array.from({ length: 4 }, pick).join("");
    return `FTB-${part()}-${part()}`;
  }
  const inviteOut = (r: any) => ({
    id: r.id, treeId: r.tree_id, role: r.role, maxUses: r.max_uses, uses: r.uses,
    expiresAt: r.expires_at, revoked: !!r.revoked, createdAt: r.created_at,
  });

  app.post("/trees/:treeId/invite-codes", auth, wrap((req, res) => {
    const { tree } = requireRole(req.params.treeId, me(req), "owner");
    const role = req.body?.role ?? "editor";
    if (role !== "viewer" && role !== "editor") throw bad("role must be viewer or editor");
    const maxUses = Math.min(100, Math.max(1, parseInt(req.body?.maxUses ?? "10", 10) || 10));
    const days = Math.min(365, Math.max(1, parseInt(req.body?.expiresInDays ?? "30", 10) || 30));
    const code = newFamilyCode();
    const row = {
      id: crypto.randomUUID(), expires_at: new Date(Date.now() + days * 86400_000).toISOString(),
      created_at: now(),
    };
    db.prepare(`INSERT INTO invite_codes (id,tree_id,code_hash,role,max_uses,uses,expires_at,revoked,created_by,created_at)
                VALUES (?,?,?,?,?,0,?,0,?,?)`)
      .run(row.id, tree.id, hashCode(code), role, maxUses, row.expires_at, me(req).id, row.created_at);
    // The plain code is returned exactly once; only its hash is stored.
    res.status(201).json({ code, invite: inviteOut(db.prepare("SELECT * FROM invite_codes WHERE id=?").get(row.id)) });
  }));

  app.get("/trees/:treeId/invite-codes", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "owner");
    const rows = db.prepare("SELECT * FROM invite_codes WHERE tree_id=? ORDER BY created_at DESC").all(req.params.treeId);
    res.json({ invites: rows.map(inviteOut) });
  }));

  app.delete("/trees/:treeId/invite-codes/:inviteId", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "owner");
    const row = db.prepare("SELECT * FROM invite_codes WHERE id=? AND tree_id=?").get(req.params.inviteId, req.params.treeId);
    if (!row) throw notFound("Invite code not found");
    db.prepare("UPDATE invite_codes SET revoked=1 WHERE id=?").run(row.id);
    res.json({ ok: true, revokedInviteId: row.id });
  }));

  // Join a family with a code and optionally bind/create your own profile.
  app.post("/invite-codes/join", auth, authLimiter, wrap((req, res) => {
    const code = reqString(req.body?.code, "code", 40);
    const invite = db.prepare("SELECT * FROM invite_codes WHERE code_hash=?").get(hashCode(code));
    if (!invite || invite.revoked) throw notFound("Invite code not found");
    if (invite.expires_at && invite.expires_at < now()) throw new ApiError(410, "code_expired", "This family code has expired");
    const tree = db.prepare("SELECT * FROM trees WHERE id=?").get(invite.tree_id);
    if (!tree) throw notFound("Family not found");
    const user = me(req);
    assertNoFamily(user, tree.id);
    const isOwner = tree.owner_id === user.id;
    const existing = db.prepare("SELECT * FROM shares WHERE tree_id=? AND (user_id=? OR email=?)")
      .get(tree.id, user.id, user.email);
    if (!isOwner && !existing) {
      if (invite.uses >= invite.max_uses) throw new ApiError(410, "code_exhausted", "This family code has no uses left");
      db.prepare("INSERT INTO shares (id,tree_id,email,user_id,role,created_at) VALUES (?,?,?,?,?,?)")
        .run(crypto.randomUUID(), tree.id, user.email, user.id, invite.role, now());
      db.prepare("UPDATE invite_codes SET uses=uses+1 WHERE id=?").run(invite.id);
    } else if (existing && RANK[invite.role as Role] > RANK[existing.role as Role]) {
      db.prepare("UPDATE shares SET role=?, user_id=? WHERE id=?").run(invite.role, user.id, existing.id);
    }

    // Bind profile: claim an existing member, or create one for the joiner.
    let boundMember: any = null;
    const memberId = typeof req.body?.memberId === "string" ? req.body.memberId : null;
    const profileName = typeof req.body?.profileName === "string" ? req.body.profileName.trim() : "";
    if (memberId) {
      const member = db.prepare("SELECT * FROM members WHERE id=? AND tree_id=?").get(memberId, tree.id);
      if (!member) throw bad("memberId is not in this family");
      if (member.linked_user_id && member.linked_user_id !== user.id) {
        throw new ApiError(409, "profile_claimed", "That profile is already bound to another account");
      }
      db.prepare("UPDATE members SET linked_user_id=?, updated_at=? WHERE id=?").run(user.id, now(), member.id);
      boundMember = memberOut(db.prepare("SELECT * FROM members WHERE id=?").get(member.id));
    } else if (profileName) {
      const already = db.prepare("SELECT * FROM members WHERE tree_id=? AND linked_user_id=?").get(tree.id, user.id);
      if (already) {
        boundMember = memberOut(already);
      } else {
        const id = crypto.randomUUID();
        db.prepare(`INSERT INTO members (id,tree_id,name,gender,notes,parent_ids,spouse_ids,linked_user_id,created_at,updated_at)
                    VALUES (?,?,?,'unknown','', '[]','[]',?,?,?)`)
          .run(id, tree.id, profileName.slice(0, 200), user.id, now(), now());
        boundMember = memberOut(db.prepare("SELECT * FROM members WHERE id=?").get(id));
      }
    }
    bindFamily(user, tree.id);
    const role: Role = isOwner ? "owner" : invite.role;
    res.json({ tree: treeOut(tree, role, memberCount(tree.id)), role, boundMember });
  }));

  app.put("/trees/:treeId/privacy", auth, wrap((req, res) => {
    const { tree, role } = requireRole(req.params.treeId, me(req), "owner");
    const discoverable = req.body?.discoverable !== undefined ? (req.body.discoverable ? 1 : 0) : tree.discoverable ?? 0;
    const hideLiving = req.body?.hideLiving !== undefined ? (req.body.hideLiving ? 1 : 0) : tree.hide_living ?? 1;
    db.prepare("UPDATE trees SET discoverable=?, hide_living=?, updated_at=? WHERE id=?")
      .run(discoverable, hideLiving, now(), tree.id);
    const updated = db.prepare("SELECT * FROM trees WHERE id=?").get(tree.id);
    res.json({ tree: treeOut(updated, role, memberCount(tree.id)) });
  }));

  // GEDCOM 5.5.1 export (Ancestry/MyHeritage/FamilySearch interchange format).
  app.get("/trees/:treeId/export.ged", auth, wrap((req, res) => {
    const { tree, role } = requireRole(req.params.treeId, me(req), "viewer");
    let members = listMembers(tree.id).map(memberOut);
    if (role === "viewer" && tree.hide_living) {
      members = members.map((m: any) => (!m.deathDate && m.linkedUserId !== me(req).id)
        ? { ...m, birthDate: null, notes: "" } : m);
    }
    const gedDate = (d: string | null) => {
      if (!d) return null;
      const months = ["JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC"];
      const [y, mo, da] = d.split("-").map(Number);
      return `${da} ${months[mo - 1]} ${y}`;
    };
    const xref = new Map(members.map((m: any, i: number) => [m.id, `@I${i + 1}@`]));
    const lines = ["0 HEAD", "1 SOUR Family Tree Builder", "1 GEDC", "2 VERS 5.5.1", "2 FORM LINEAGE-LINKED", "1 CHAR UTF-8"];
    const families: Array<{ husband?: string; wife?: string; children: string[] }> = [];
    const famKey = new Map<string, number>();
    for (const m of members) {
      lines.push(`0 ${xref.get(m.id)} INDI`, `1 NAME ${m.name.replace(/\n/g, " ")}`);
      if (m.gender === "male") lines.push("1 SEX M");
      if (m.gender === "female") lines.push("1 SEX F");
      if (m.birthDate) lines.push("1 BIRT", `2 DATE ${gedDate(m.birthDate)}`);
      if (m.deathDate) lines.push("1 DEAT", `2 DATE ${gedDate(m.deathDate)}`);
      if (m.notes) lines.push(`1 NOTE ${m.notes.replace(/\n/g, " ").slice(0, 500)}`);
      if (m.parentIds.length) {
        const key = [...m.parentIds].sort().join("|");
        if (!famKey.has(key)) {
          const parents = m.parentIds.map((id: string) => members.find((x: any) => x.id === id)).filter(Boolean);
          families.push({
            husband: parents.find((p: any) => p.gender === "male")?.id ?? parents[0]?.id,
            wife: parents.find((p: any) => p.gender === "female")?.id ?? parents[1]?.id,
            children: [],
          });
          famKey.set(key, families.length - 1);
        }
        families[famKey.get(key)!].children.push(m.id);
      }
    }
    families.forEach((f, i) => {
      lines.push(`0 @F${i + 1}@ FAM`);
      if (f.husband && xref.has(f.husband)) lines.push(`1 HUSB ${xref.get(f.husband)}`);
      if (f.wife && xref.has(f.wife) && f.wife !== f.husband) lines.push(`1 WIFE ${xref.get(f.wife)}`);
      for (const c of f.children) if (xref.has(c)) lines.push(`1 CHIL ${xref.get(c)}`);
    });
    lines.push("0 TRLR");
    res.setHeader("content-type", "text/plain; charset=utf-8");
    res.setHeader("content-disposition", `attachment; filename="${tree.name.replace(/[^\w-]+/g, "_")}.ged"`);
    res.send(lines.join("\n") + "\n");
  }));

  const publicMember = (m: any, treeName: string) => ({
    id: m.id, treeId: m.treeId, treeName, name: m.name, gender: m.gender,
    birthYear: m.birthDate ? parseInt(m.birthDate.slice(0, 4), 10) : null,
    deathYear: m.deathDate ? parseInt(m.deathDate.slice(0, 4), 10) : null,
    living: !m.deathDate,
  });

  // Recommendations: compare one of my trees against discoverable families.
  app.get("/matching/recommendations", auth, wrap((req, res) => {
    const treeId = typeof req.query.treeId === "string" ? req.query.treeId : "";
    if (!treeId) throw bad("treeId query parameter is required");
    requireRole(treeId, me(req), "viewer");
    const mine = listMembers(treeId).map(memberOut) as MatchMember[];
    const others = db.prepare(`
      SELECT t.* FROM trees t WHERE t.discoverable=1 AND t.id<>? AND t.owner_id<>?
        AND NOT EXISTS (SELECT 1 FROM shares s WHERE s.tree_id=t.id AND (s.user_id=? OR s.email=?))
      LIMIT 200`).all(treeId, me(req).id, me(req).id, me(req).email);
    const recommendations: any[] = [];
    for (const other of others) {
      const otherMembers = listMembers(other.id).map(memberOut) as MatchMember[];
      const visible = (m: MatchMember) => !(other.hide_living && !m.deathDate);
      for (const r of recommend(mine, otherMembers, visible)) {
        recommendations.push({
          type: r.type, score: r.score, reasons: r.reasons,
          myMember: publicMember(r.myMember, ""),
          otherMember: publicMember(r.otherMember, other.name),
          myDistance: r.myDistance ?? null, otherDistance: r.otherDistance ?? null,
          myDescendant: r.myDescendant ? publicMember(r.myDescendant, "") : null,
          otherDescendant: r.otherDescendant && visible(r.otherDescendant)
            ? publicMember(r.otherDescendant, other.name) : null,
        });
      }
    }
    recommendations.sort((a, b) => b.score - a.score);
    res.json({ recommendations: recommendations.slice(0, 50) });
  }));

  const linkRequestOut = (r: any) => {
    const src = db.prepare("SELECT * FROM members WHERE id=?").get(r.source_member_id);
    const tgt = db.prepare("SELECT * FROM members WHERE id=?").get(r.target_member_id);
    const srcTree = db.prepare("SELECT name FROM trees WHERE id=?").get(r.source_tree_id);
    const tgtTree = db.prepare("SELECT name, hide_living FROM trees WHERE id=?").get(r.target_tree_id);
    const mask = (m: any, treeName: string, hideLiving: boolean) => m ? publicMember(
      { ...memberOut(m), birthDate: hideLiving && !m.death_date ? null : m.birth_date }, treeName) : null;
    return {
      id: r.id, kind: r.kind, message: r.message, status: r.status,
      createdAt: r.created_at, respondedAt: r.responded_at,
      sourceTreeId: r.source_tree_id, targetTreeId: r.target_tree_id,
      sourceMember: mask(src, srcTree?.name ?? "", false),
      targetMember: mask(tgt, tgtTree?.name ?? "", !!tgtTree?.hide_living),
      mine: r.requester_id === undefined ? undefined : undefined,
    };
  };

  app.post("/matching/link-requests", auth, wrap((req, res) => {
    const sourceTreeId = reqString(req.body?.sourceTreeId, "sourceTreeId", 100);
    const sourceMemberId = reqString(req.body?.sourceMemberId, "sourceMemberId", 100);
    const targetTreeId = reqString(req.body?.targetTreeId, "targetTreeId", 100);
    const targetMemberId = reqString(req.body?.targetMemberId, "targetMemberId", 100);
    requireRole(sourceTreeId, me(req), "editor");
    const targetTree = db.prepare("SELECT * FROM trees WHERE id=?").get(targetTreeId);
    if (!targetTree) throw notFound("Target family not found");
    let targetAccess = false;
    try { treeAccess(targetTreeId, me(req)); targetAccess = true; } catch { /* discoverable check below */ }
    if (!targetAccess && !targetTree.discoverable) throw notFound("Target family not found");
    if (!db.prepare("SELECT id FROM members WHERE id=? AND tree_id=?").get(sourceMemberId, sourceTreeId)) throw bad("sourceMemberId is not in source tree");
    const targetMember = db.prepare("SELECT * FROM members WHERE id=? AND tree_id=?").get(targetMemberId, targetTreeId);
    if (!targetMember) throw bad("targetMemberId is not in target tree");
    if (targetTree.hide_living && !targetMember.death_date && !targetAccess) {
      throw forbidden("Living profiles are private in that family");
    }
    const dupe = db.prepare(`SELECT id FROM link_requests WHERE source_member_id=? AND target_member_id=? AND status='pending'`)
      .get(sourceMemberId, targetMemberId);
    if (dupe) throw new ApiError(409, "request_pending", "A link request for these profiles is already pending");
    const kind = req.body?.kind === "possible_same_person" ? "possible_same_person" : "common_ancestor";
    const row = { id: crypto.randomUUID(), created_at: now() };
    db.prepare(`INSERT INTO link_requests (id,requester_id,source_tree_id,source_member_id,target_tree_id,target_member_id,kind,message,status,created_at)
                VALUES (?,?,?,?,?,?,?,?, 'pending', ?)`)
      .run(row.id, me(req).id, sourceTreeId, sourceMemberId, targetTreeId, targetMemberId, kind,
           optString(req.body?.message, "message", 1000), row.created_at);
    notifyFamily(targetTreeId, me(req).id, "link_request", me(req).name, me(req).name);
    res.status(201).json({ request: linkRequestOut(db.prepare("SELECT * FROM link_requests WHERE id=?").get(row.id)) });
  }));

  app.get("/matching/link-requests", auth, wrap((req, res) => {
    const rows = db.prepare(`
      SELECT r.* FROM link_requests r JOIN trees t ON t.id=r.target_tree_id
      WHERE r.requester_id=? OR t.owner_id=? ORDER BY r.created_at DESC LIMIT 100`)
      .all(me(req).id, me(req).id);
    res.json({ requests: rows.map((r: any) => ({ ...linkRequestOut(r), direction: r.requester_id === me(req).id ? "outgoing" : "incoming" })) });
  }));

  const respondLink = (status: "accepted" | "rejected") => wrap((req, res) => {
    const row = db.prepare("SELECT * FROM link_requests WHERE id=?").get(req.params.requestId);
    if (!row) throw notFound("Link request not found");
    requireRole(row.target_tree_id, me(req), "owner");
    if (row.status !== "pending") throw new ApiError(409, "already_responded", `Request already ${row.status}`);
    db.prepare("UPDATE link_requests SET status=?, responded_at=? WHERE id=?").run(status, now(), row.id);
    let link = null;
    if (status === "accepted") {
      const [treeA, memberA, treeB, memberB] =
        row.source_tree_id < row.target_tree_id
          ? [row.source_tree_id, row.source_member_id, row.target_tree_id, row.target_member_id]
          : [row.target_tree_id, row.target_member_id, row.source_tree_id, row.source_member_id];
      const existing = db.prepare("SELECT * FROM member_links WHERE tree_a=? AND member_a=? AND tree_b=? AND member_b=?")
        .get(treeA, memberA, treeB, memberB);
      if (!existing) {
        const id = crypto.randomUUID();
        db.prepare("INSERT INTO member_links (id,tree_a,member_a,tree_b,member_b,created_at) VALUES (?,?,?,?,?,?)")
          .run(id, treeA, memberA, treeB, memberB, now());
        link = { id, treeA, memberA, treeB, memberB };
      } else {
        link = { id: existing.id, treeA, memberA, treeB, memberB };
      }
    }
    res.json({ request: linkRequestOut(db.prepare("SELECT * FROM link_requests WHERE id=?").get(row.id)), link });
  });
  app.post("/matching/link-requests/:requestId/accept", auth, respondLink("accepted"));
  app.post("/matching/link-requests/:requestId/reject", auth, respondLink("rejected"));

  app.get("/matching/links", auth, wrap((req, res) => {
    const rows = db.prepare(`
      SELECT l.* FROM member_links l
      JOIN trees ta ON ta.id=l.tree_a JOIN trees tb ON tb.id=l.tree_b
      WHERE ta.owner_id=? OR tb.owner_id=?
         OR EXISTS (SELECT 1 FROM shares s WHERE (s.tree_id=l.tree_a OR s.tree_id=l.tree_b) AND (s.user_id=? OR s.email=?))
      ORDER BY l.created_at DESC LIMIT 100`).all(me(req).id, me(req).id, me(req).id, me(req).email);
    res.json({ links: rows.map((l: any) => ({
      id: l.id, treeA: l.tree_a, memberA: l.member_a, treeB: l.tree_b, memberB: l.member_b, createdAt: l.created_at,
    })) });
  }));


  // ---------- phase 3: media, events, memories, places, reminders,
  // duplicates/merge, insights, GEDCOM import, printable poster ----------
  const memberInTree = (treeId: string, memberId: string) => {
    const m = db.prepare("SELECT * FROM members WHERE id=? AND tree_id=?").get(memberId, treeId);
    if (!m) throw notFound("Member not found");
    return m;
  };
  const eventOut = (e: any) => ({ id: e.id, treeId: e.tree_id, memberId: e.member_id, title: e.title, date: e.date, place: e.place, description: e.description, createdAt: e.created_at });
  const memoryOut = (m: any) => ({ id: m.id, treeId: m.tree_id, memberId: m.member_id, title: m.title, body: m.body, date: m.date, photoUrl: m.photo_url, createdAt: m.created_at });
  const mediaOut = (m: any) => ({ id: m.id, treeId: m.tree_id, memberId: m.member_id, url: m.url, caption: m.caption, createdAt: m.created_at });

  app.get("/trees/:treeId/timeline", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const members = listMembers(req.params.treeId).map(memberOut);
    const entries: any[] = [];
    for (const m of members) {
      if (m.birthDate) entries.push({ date: m.birthDate, kind: "birth", memberId: m.id, title: m.name, place: m.birthPlace });
      if (m.deathDate) entries.push({ date: m.deathDate, kind: "death", memberId: m.id, title: m.name, place: m.deathPlace });
      if (m.marriageDate) entries.push({ date: m.marriageDate, kind: "marriage", memberId: m.id, title: m.name, place: "" });
    }
    for (const e of db.prepare("SELECT * FROM life_events WHERE tree_id=? AND date IS NOT NULL").all(req.params.treeId)) {
      entries.push({ date: e.date, kind: "event", memberId: e.member_id, title: e.title, place: e.place });
    }
    for (const m of db.prepare("SELECT * FROM memories WHERE tree_id=? AND date IS NOT NULL").all(req.params.treeId)) {
      entries.push({ date: m.date, kind: "memory", memberId: m.member_id, title: m.title, place: "" });
    }
    entries.sort((a, b) => a.date.localeCompare(b.date));
    res.json({ timeline: entries });
  }));

  app.get("/trees/:treeId/places", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const map = new Map<string, Set<string>>();
    const add = (place: string, memberId: string) => {
      const p = (place ?? "").trim(); if (!p) return;
      if (!map.has(p)) map.set(p, new Set());
      map.get(p)!.add(memberId);
    };
    for (const m of listMembers(req.params.treeId).map(memberOut)) { add(m.birthPlace, m.id); add(m.deathPlace, m.id); }
    for (const e of db.prepare("SELECT * FROM life_events WHERE tree_id=?").all(req.params.treeId)) add(e.place, e.member_id);
    res.json({ places: [...map.entries()].map(([place, ids]) => ({
      place, memberIds: [...ids],
      mapUrl: `https://www.openstreetmap.org/search?query=${encodeURIComponent(place)}`,
    })).sort((a, b) => b.memberIds.length - a.memberIds.length) });
  }));

  // Where relatives are living: city clusters for the family map.
  // Only living members who opted in (show_on_map) are included;
  // exact addresses are never stored, so none can leak here.
  app.get("/trees/:treeId/locations", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const members = listMembers(req.params.treeId).map(memberOut);
    const groups = new Map<string, any>();
    let hidden = 0;
    for (const m of members) {
      if (m.deathDate) continue;
      const city = (m.livingCity ?? "").trim();
      if (!m.showOnMap || !city) { hidden++; continue; }
      const country = (m.livingCountry ?? "").trim();
      const key = `${city.toLowerCase()}|${country.toLowerCase()}`;
      if (!groups.has(key)) groups.set(key, { city, country, members: [] });
      groups.get(key).members.push({ id: m.id, name: m.name, photoUrl: m.photoUrl });
    }
    const locations = [...groups.values()]
      .map((g) => ({ ...g, count: g.members.length }))
      .sort((a, b) => b.count - a.count || a.city.localeCompare(b.city));
    res.json({ locations, hiddenCount: hidden,
      cityCount: locations.length,
      countryCount: new Set(locations.map((g) => g.country.toLowerCase()).filter(Boolean)).size });
  }));

  app.get("/trees/:treeId/reminders", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const within = Math.min(366, Math.max(1, parseInt(String(req.query.withinDays ?? "60"), 10) || 60));
    const today = new Date(); today.setUTCHours(0, 0, 0, 0);
    const nextAnnual = (iso: string) => {
      const [, mo, da] = iso.split("-").map(Number);
      let d = new Date(Date.UTC(today.getUTCFullYear(), mo - 1, da));
      if (d < today) d = new Date(Date.UTC(today.getUTCFullYear() + 1, mo - 1, da));
      return d;
    };
    const reminders: any[] = [];
    const seen = new Set<string>();
    for (const m of listMembers(req.params.treeId).map(memberOut)) {
      const push = (kind: string, iso: string | null) => {
        if (!iso) return;
        const date = nextAnnual(iso);
        const daysAway = Math.round((date.getTime() - today.getTime()) / 86400000);
        if (daysAway <= within) reminders.push({
          memberId: m.id, name: m.name, kind, date: date.toISOString().slice(0, 10),
          daysAway, years: date.getUTCFullYear() - parseInt(iso.slice(0, 4), 10),
        });
      };
      if (!m.deathDate) push("birthday", m.birthDate);
      if (m.deathDate) push("remembrance", m.deathDate);
      if (m.marriageDate) {
        const key = [m.id, ...(m.spouseIds ?? [])].sort().join("|");
        if (!seen.has(key)) { seen.add(key); push("anniversary", m.marriageDate); }
      }
    }
    reminders.sort((a, b) => a.daysAway - b.daysAway);
    res.json({ reminders });
  }));

  app.get("/trees/:treeId/insights", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const members = listMembers(req.params.treeId).map(memberOut);
    const lifespans = members.filter((m: any) => m.birthDate && m.deathDate)
      .map((m: any) => parseInt(m.deathDate.slice(0, 4)) - parseInt(m.birthDate.slice(0, 4)));
    const childCount = new Map<string, number>();
    for (const m of members) for (const p of m.parentIds) childCount.set(p, (childCount.get(p) ?? 0) + 1);
    const surnames: Record<string, number> = {};
    for (const m of members) {
      const parts = m.name.trim().split(/\s+/);
      if (parts.length > 1) surnames[parts[parts.length - 1]] = (surnames[parts[parts.length - 1]] ?? 0) + 1;
    }
    res.json({ insights: {
      averageLifespan: lifespans.length ? lifespans.reduce((a: number, b: number) => a + b, 0) / lifespans.length : null,
      longestLifespan: lifespans.length ? Math.max(...lifespans) : null,
      mostChildren: childCount.size ? Math.max(...childCount.values()) : 0,
      surnameCounts: surnames,
      withPhotos: members.filter((m: any) => m.photoUrl || m.photoUrls.length).length,
      memories: (db.prepare("SELECT COUNT(*) c FROM memories WHERE tree_id=?").get(req.params.treeId) as any).c,
      events: (db.prepare("SELECT COUNT(*) c FROM life_events WHERE tree_id=?").get(req.params.treeId) as any).c,
      media: (db.prepare("SELECT COUNT(*) c FROM media WHERE tree_id=?").get(req.params.treeId) as any).c,
    }});
  }));

  app.get("/trees/:treeId/duplicates", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const members = listMembers(req.params.treeId).map(memberOut);
    const norm = (n: string) => n.toLowerCase().replace(/^(haji|muhammad|mohammad|md)\s+/, "").trim();
    const duplicates: any[] = [];
    for (let i = 0; i < members.length; i++) for (let j = i + 1; j < members.length; j++) {
      const a = members[i], b = members[j];
      let score = norm(a.name) === norm(b.name) ? 90 : 0;
      const reasons: string[] = score ? ["name"] : [];
      if (a.birthDate && b.birthDate && a.birthDate.slice(0, 4) === b.birthDate.slice(0, 4)) { score += 25; reasons.push("birthYear"); }
      if (a.parentIds.some((p: string) => b.parentIds.includes(p))) { score += 15; reasons.push("sameParent"); }
      if (score >= 55) duplicates.push({ a: { id: a.id, name: a.name }, b: { id: b.id, name: b.name }, score: Math.min(100, score), reasons });
    }
    res.json({ duplicates: duplicates.sort((x, y) => y.score - x.score) });
  }));

  app.post("/trees/:treeId/members/:memberId/merge", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const keep = memberInTree(req.params.treeId, req.params.memberId);
    const dropId = reqString(req.body?.duplicateId, "duplicateId", 100);
    if (dropId === keep.id) throw bad("Cannot merge a member into themselves");
    const drop = memberInTree(req.params.treeId, dropId);
    db.exec("BEGIN");
    try {
      const fill = (col: string) => keep[col] ?? drop[col];
      db.prepare(`UPDATE members SET birth_date=?, death_date=?, photo_url=?,
        birth_place=CASE WHEN birth_place='' THEN ? ELSE birth_place END,
        occupation=CASE WHEN occupation='' THEN ? ELSE occupation END,
        marriage_date=?, updated_at=? WHERE id=?`)
        .run(fill("birth_date"), fill("death_date"), fill("photo_url"), drop.birth_place, drop.occupation, fill("marriage_date"), now(), keep.id);
      for (const table of ["life_events", "memories", "media"]) {
        db.prepare(`UPDATE ${table} SET member_id=? WHERE member_id=?`).run(keep.id, drop.id);
      }
      for (const m of listMembers(req.params.treeId)) {
        const parents = [...new Set(JSON.parse(m.parent_ids).map((id: string) => id === drop.id ? keep.id : id))].filter((id) => id !== m.id);
        const spouses = [...new Set(JSON.parse(m.spouse_ids).map((id: string) => id === drop.id ? keep.id : id))].filter((id) => id !== m.id);
        db.prepare("UPDATE members SET parent_ids=?, spouse_ids=?, updated_at=? WHERE id=?")
          .run(JSON.stringify(parents.slice(0, 2)), JSON.stringify(spouses), now(), m.id);
      }
      db.prepare("DELETE FROM members WHERE id=?").run(drop.id);
      db.exec("COMMIT");
    } catch (e) { db.exec("ROLLBACK"); throw e; }
    res.json({ member: memberOut(db.prepare("SELECT * FROM members WHERE id=?").get(keep.id)), mergedId: drop.id });
  }));

  const crud = (table: string, out: (r: any) => any, fields: (body: any) => Record<string, unknown>) => {
    app.get(`/trees/:treeId/members/:memberId/${table}`, auth, wrap((req, res) => {
      requireRole(req.params.treeId, me(req), "viewer");
      memberInTree(req.params.treeId, req.params.memberId);
      const rows = db.prepare(`SELECT * FROM ${table} WHERE tree_id=? AND member_id=? ORDER BY created_at`).all(req.params.treeId, req.params.memberId);
      res.json({ items: rows.map(out) });
    }));
    app.post(`/trees/:treeId/members/:memberId/${table}`, auth, wrap((req, res) => {
      requireRole(req.params.treeId, me(req), "editor");
      memberInTree(req.params.treeId, req.params.memberId);
      const values = fields(req.body ?? {});
      const row = { id: crypto.randomUUID(), tree_id: req.params.treeId, member_id: req.params.memberId, ...values, created_at: now() };
      const cols = Object.keys(row);
      db.prepare(`INSERT INTO ${table} (${cols.join(",")}) VALUES (${cols.map(() => "?").join(",")})`)
        .run(...cols.map((c) => (row as any)[c]));
      res.status(201).json({ item: out(db.prepare(`SELECT * FROM ${table} WHERE id=?`).get(row.id)) });
    }));
    app.delete(`/trees/:treeId/members/:memberId/${table}/:itemId`, auth, wrap((req, res) => {
      requireRole(req.params.treeId, me(req), "editor");
      const info = db.prepare(`DELETE FROM ${table} WHERE id=? AND tree_id=? AND member_id=?`)
        .run(req.params.itemId, req.params.treeId, req.params.memberId);
      if (!info.changes) throw notFound("Item not found");
      res.json({ ok: true });
    }));
  };
  crud("life_events", eventOut, (b) => ({
    title: reqString(b.title, "title", 300),
    date: b.date !== undefined ? optDate(b.date, "date") : null,
    place: optString(b.place, "place", 300),
    description: optString(b.description, "description", 5000),
  }));
  crud("memories", memoryOut, (b) => ({
    title: reqString(b.title, "title", 300),
    body: optString(b.body, "body", 20000),
    date: b.date !== undefined ? optDate(b.date, "date") : null,
    photo_url: b.photoUrl ? optString(b.photoUrl, "photoUrl", 2000) : null,
  }));
  crud("media", mediaOut, (b) => ({
    url: reqString(b.url, "url", 2000),
    caption: optString(b.caption, "caption", 500),
  }));

  app.post("/trees/import-gedcom", auth, wrap((req, res) => {
    const text = reqString(req.body?.gedcom, "gedcom", 1000000);
    const name = optString(req.body?.name, "name", 200, "Imported family");
    const indis = new Map<string, any>();
    const fams = new Map<string, any>();
    let cur: any = null, kind = "", event = "";
    for (const raw of text.split(/\r?\n/)) {
      const m = raw.trim().match(/^(\d+)\s+(?:(@[^@]+@)\s+)?(\S+)(?:\s+(.*))?$/);
      if (!m) continue;
      const level = Number(m[1]), xref = m[2], tag = m[3], value = (m[4] ?? "").trim();
      if (level === 0) {
        kind = tag; event = ""; cur = null;
        if (tag === "INDI" && xref) { cur = { name: "", gender: "unknown", children: [] }; indis.set(xref, cur); }
        if (tag === "FAM" && xref) { cur = { children: [] }; fams.set(xref, cur); }
        continue;
      }
      if (!cur) continue;
      const gedDate = (v: string) => {
        const months = ["JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC"];
        const dm = v.toUpperCase().match(/(\d{1,2})\s+([A-Z]{3})\s+(\d{4})/);
        if (dm) return `${dm[3]}-${String(months.indexOf(dm[2]) + 1).padStart(2, "0")}-${dm[1].padStart(2, "0")}`;
        const ym = v.match(/\b(\d{4})\b/); return ym ? `${ym[1]}-01-01` : null;
      };
      if (kind === "INDI") {
        if (level === 1) {
          event = ["BIRT", "DEAT"].includes(tag) ? tag : "";
          if (tag === "NAME") cur.name = value.replace(/\//g, "").replace(/\s+/g, " ").trim();
          if (tag === "SEX") cur.gender = value === "M" ? "male" : value === "F" ? "female" : "other";
          if (tag === "OCCU") cur.occupation = value;
          if (tag === "NOTE") cur.notes = value;
        } else if (level === 2 && tag === "DATE") {
          if (event === "BIRT") cur.birthDate = gedDate(value);
          if (event === "DEAT") cur.deathDate = gedDate(value);
        } else if (level === 2 && tag === "PLAC") {
          if (event === "BIRT") cur.birthPlace = value;
          if (event === "DEAT") cur.deathPlace = value;
        }
      } else if (kind === "FAM") {
        if (level === 1) {
          event = tag === "MARR" ? "MARR" : "";
          if (tag === "HUSB") cur.husb = value;
          if (tag === "WIFE") cur.wife = value;
          if (tag === "CHIL") cur.children.push(value);
        } else if (level === 2 && tag === "DATE" && event === "MARR") cur.marriage = gedDate(value);
      }
    }
    const people = [...indis.entries()].filter(([, v]) => v.name);
    if (!people.length) throw bad("No people found in GEDCOM");
    const existingFam = familyOf(me(req));
    if (existingFam) requireRole(existingFam.id, me(req), "editor");
    const treeId = existingFam ? existingFam.id : crypto.randomUUID();
    const idMap = new Map(people.map(([xref]) => [xref, crypto.randomUUID()]));
    db.exec("BEGIN");
    try {
      const ts = now();
      if (!existingFam) {
        db.prepare("INSERT INTO trees (id,owner_id,name,description,created_at,updated_at) VALUES (?,?,?,?,?,?)")
          .run(treeId, me(req).id, name, "", ts, ts);
      }
      for (const [xref, v] of people) {
        db.prepare(`INSERT INTO members (id,tree_id,name,gender,birth_date,death_date,notes,parent_ids,spouse_ids,birth_place,death_place,occupation,created_at,updated_at)
                    VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)`)
          .run(idMap.get(xref), treeId, v.name, v.gender, v.birthDate ?? null, v.deathDate ?? null, v.notes ?? "",
               "[]", "[]", v.birthPlace ?? "", v.deathPlace ?? "", v.occupation ?? "", ts, ts);
      }
      for (const fam of fams.values()) {
        const husb = idMap.get(fam.husb), wife = idMap.get(fam.wife);
        if (husb && wife) {
          db.prepare("UPDATE members SET spouse_ids=?, marriage_date=? WHERE id=?").run(JSON.stringify([wife]), fam.marriage ?? null, husb);
          db.prepare("UPDATE members SET spouse_ids=?, marriage_date=? WHERE id=?").run(JSON.stringify([husb]), fam.marriage ?? null, wife);
        }
        for (const childRef of fam.children) {
          const child = idMap.get(childRef);
          if (child) db.prepare("UPDATE members SET parent_ids=? WHERE id=?")
            .run(JSON.stringify([husb, wife].filter(Boolean)), child);
        }
      }
      db.exec("COMMIT");
    } catch (e) { db.exec("ROLLBACK"); throw e; }
    if (!existingFam) bindFamily(me(req), treeId);
    const tree = db.prepare("SELECT * FROM trees WHERE id=?").get(treeId);
    const role = existingFam ? treeAccess(treeId, me(req)).role : "owner";
    res.status(201).json({ tree: treeOut(tree, role, memberCount(treeId)), members: listMembers(treeId).map(memberOut), mergedIntoExistingFamily: !!existingFam });
  }));

  app.get("/trees/:treeId/poster.svg", auth, wrap((req, res) => {
    const { tree } = requireRole(req.params.treeId, me(req), "viewer");
    const members = listMembers(tree.id).map(memberOut);
    const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    const cols = Math.max(1, Math.ceil(Math.sqrt(members.length)));
    const w = cols * 190 + 40, h = Math.ceil(members.length / cols) * 130 + 120;
    const cards = members.map((m: any, i: number) => {
      const x = 20 + (i % cols) * 190, y = 90 + Math.floor(i / cols) * 130;
      const years = [m.birthDate?.slice(0, 4), m.deathDate?.slice(0, 4)].filter(Boolean).join(" – ");
      return `<rect x="${x}" y="${y}" width="170" height="110" rx="14" fill="white" stroke="#147A5C"/>`
        + `<text x="${x + 85}" y="${y + 48}" text-anchor="middle" font-family="Arial" font-weight="bold" font-size="14">${esc(m.name)}</text>`
        + `<text x="${x + 85}" y="${y + 72}" text-anchor="middle" font-family="Arial" font-size="12" fill="#666">${esc(years)}</text>`;
    }).join("\n");
    res.setHeader("content-type", "image/svg+xml; charset=utf-8");
    res.send(`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">`
      + `<rect width="100%" height="100%" fill="#F7F5EF"/>`
      + `<text x="${w / 2}" y="50" text-anchor="middle" font-family="Georgia,serif" font-size="30" fill="#147A5C">${esc(tree.name)}</text>`
      + cards + `</svg>`);
  }));

  // ---------- photo albums / notifications / offline sync ----------
  // Albums: one relative uploads, everyone in the family can view and
  // download. Viewers read/download family albums; editors upload and
  // manage; 'editors' albums are hidden from viewers.
  const albumPhotoOut = (treeId: string, albumId: string, r: any) => ({
    id: r.id, caption: r.caption, uploadedBy: r.uploaded_by,
    url: r.url ?? `/trees/${treeId}/albums/${albumId}/photos/${r.id}/download`,
    createdAt: r.created_at, updatedAt: r.updated_at,
  });
  const albumOut = (a: any, role: Role) => ({
    id: a.id, title: a.title, description: a.description,
    visibility: a.visibility, createdBy: a.created_by,
    createdAt: a.created_at, updatedAt: a.updated_at,
    photos: db.prepare(
      "SELECT * FROM album_photos WHERE album_id=? ORDER BY created_at"
    ).all(a.id).map((r: any) => albumPhotoOut(a.tree_id, a.id, r)),
  });
  function albumInTree(treeId: string, albumId: string, role: Role) {
    const album = db.prepare("SELECT * FROM albums WHERE id=? AND tree_id=?")
      .get(albumId, treeId);
    if (!album || (album.visibility === "editors" && role === "viewer")) {
      throw notFound("Album not found");
    }
    return album;
  }
  /// Notify every other family member (owner + shares).
  function notifyFamily(treeId: string, exceptUserId: string,
      kind: string, title: string, memberName = "", memberId: string | null = null) {
    const tree = db.prepare("SELECT owner_id FROM trees WHERE id=?").get(treeId);
    const recipients = new Set<string>();
    if (tree) recipients.add(tree.owner_id);
    for (const s of db.prepare(
      "SELECT user_id, email FROM shares WHERE tree_id=?").all(treeId) as any[]) {
      if (s.user_id) recipients.add(s.user_id);
      else {
        const u = db.prepare("SELECT id FROM users WHERE email=?").get(s.email);
        if (u) recipients.add(u.id);
      }
    }
    for (const userId of recipients) {
      if (userId === exceptUserId) continue;
      db.prepare(`INSERT INTO notifications
        (id,user_id,tree_id,kind,title,member_id,member_name,created_at)
        VALUES (?,?,?,?,?,?,?,?)`)
        .run(crypto.randomUUID(), userId, treeId, kind, title, memberId,
             memberName, now());
    }
  }

  app.get("/trees/:treeId/albums", auth, wrap((req, res) => {
    const { role } = requireRole(req.params.treeId, me(req), "viewer");
    const rows = db.prepare(
      "SELECT * FROM albums WHERE tree_id=? ORDER BY created_at"
    ).all(req.params.treeId)
      .filter((a: any) => role !== "viewer" || a.visibility === "family");
    res.json({ albums: rows.map((a: any) => albumOut(a, role)) });
  }));

  app.post("/trees/:treeId/albums", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const title = reqString(req.body?.title, "title", 200);
    const description = optString(req.body?.description, "description", 2000);
    const visibility = req.body?.visibility === "editors" ? "editors" : "family";
    const id = typeof req.body?.id === "string" && req.body.id
      ? req.body.id : crypto.randomUUID();
    const ts = now();
    db.prepare(`INSERT INTO albums
      (id,tree_id,title,description,visibility,created_by,created_by_user,created_at,updated_at)
      VALUES (?,?,?,?,?,?,?,?,?)
      ON CONFLICT(id) DO UPDATE SET title=excluded.title,
        description=excluded.description, visibility=excluded.visibility,
        updated_at=excluded.updated_at`)
      .run(id, req.params.treeId, title, description, visibility,
           me(req).name, me(req).id, ts, ts);
    const album = db.prepare("SELECT * FROM albums WHERE id=?").get(id);
    res.status(201).json({ album: albumOut(album, "editor") });
  }));

  app.put("/trees/:treeId/albums/:albumId", auth, wrap((req, res) => {
    const { role } = requireRole(req.params.treeId, me(req), "editor");
    const album = albumInTree(req.params.treeId, req.params.albumId, role);
    db.prepare("UPDATE albums SET title=?, description=?, visibility=?, updated_at=? WHERE id=?")
      .run(
        req.body?.title !== undefined ? reqString(req.body.title, "title", 200) : album.title,
        req.body?.description !== undefined ? optString(req.body.description, "description", 2000) : album.description,
        req.body?.visibility === "editors" ? "editors"
          : req.body?.visibility === "family" ? "family" : album.visibility,
        now(), album.id);
    res.json({ album: albumOut(
      db.prepare("SELECT * FROM albums WHERE id=?").get(album.id), role) });
  }));

  app.delete("/trees/:treeId/albums/:albumId", auth, wrap((req, res) => {
    const { role } = requireRole(req.params.treeId, me(req), "editor");
    const album = albumInTree(req.params.treeId, req.params.albumId, role);
    db.prepare("DELETE FROM albums WHERE id=?").run(album.id);
    db.prepare(`INSERT INTO tombstones (tree_id,entity_id,deleted_at)
      VALUES (?,?,?) ON CONFLICT(tree_id,entity_id)
      DO UPDATE SET deleted_at=excluded.deleted_at`)
      .run(req.params.treeId, album.id, now());
    res.json({ ok: true, deletedAlbumId: album.id });
  }));

  app.post("/trees/:treeId/albums/:albumId/photos", auth, wrap((req, res) => {
    const { role } = requireRole(req.params.treeId, me(req), "editor");
    const album = albumInTree(req.params.treeId, req.params.albumId, role);
    const caption = optString(req.body?.caption, "caption", 500);
    const id = typeof req.body?.id === "string" && req.body.id
      ? req.body.id : crypto.randomUUID();
    let data: Buffer | null = null;
    let url: string | null = null;
    let mimeType = "image/jpeg";
    if (req.body?.dataBase64) {
      mimeType = reqString(req.body.mimeType ?? "image/jpeg", "mimeType", 60).toLowerCase();
      if (!["image/jpeg", "image/png", "image/webp"].includes(mimeType)) {
        throw bad("mimeType must be image/jpeg, image/png or image/webp");
      }
      data = Buffer.from(reqString(req.body.dataBase64, "dataBase64", 4_400_000), "base64");
      if (data.length < 100) throw bad("photo data is too small");
      if (data.length > 3_000_000) throw bad("photo must be at most 3 MB after compression");
      const isJpeg = data[0] === 0xff && data[1] === 0xd8;
      const isPng = data.subarray(0, 8).equals(Buffer.from([137,80,78,71,13,10,26,10]));
      const isWebp = data.subarray(0, 4).toString() === "RIFF" && data.subarray(8, 12).toString() === "WEBP";
      if ((mimeType === "image/jpeg" && !isJpeg) ||
          (mimeType === "image/png" && !isPng) ||
          (mimeType === "image/webp" && !isWebp)) {
        throw bad("photo bytes do not match mimeType");
      }
    } else if (req.body?.url) {
      url = reqString(req.body.url, "url", 2000);
    } else {
      throw bad("dataBase64 or url is required");
    }
    const ts = now();
    db.prepare(`INSERT INTO album_photos
      (id,album_id,tree_id,caption,uploaded_by,uploaded_by_user,mime_type,data,url,created_at,updated_at)
      VALUES (?,?,?,?,?,?,?,?,?,?,?)
      ON CONFLICT(id) DO UPDATE SET caption=excluded.caption,
        data=excluded.data, url=excluded.url, updated_at=excluded.updated_at`)
      .run(id, album.id, req.params.treeId, caption, me(req).name,
           me(req).id, mimeType, data, url, ts, ts);
    db.prepare("UPDATE albums SET updated_at=? WHERE id=?").run(ts, album.id);
    notifyFamily(req.params.treeId, me(req).id, "album_photo",
      album.title, album.title);
    const row = db.prepare("SELECT * FROM album_photos WHERE id=?").get(id);
    res.status(201).json({ photo: albumPhotoOut(req.params.treeId, album.id, row) });
  }));

  // Download/view one album photo. Auth + family role required, so a
  // viewer can download family albums but not editors-only ones.
  app.get("/trees/:treeId/albums/:albumId/photos/:photoId/download",
    auth, wrap((req, res) => {
      const { role } = requireRole(req.params.treeId, me(req), "viewer");
      const album = albumInTree(req.params.treeId, req.params.albumId, role);
      const row = db.prepare(
        "SELECT * FROM album_photos WHERE id=? AND album_id=?")
        .get(req.params.photoId, album.id);
      if (!row) throw notFound("Photo not found");
      if (!row.data && row.url) return res.redirect(row.url);
      res.setHeader("Content-Type", row.mime_type);
      res.setHeader("Content-Disposition",
        `attachment; filename="family-photo-${row.id}.jpg"`);
      res.setHeader("X-Content-Type-Options", "nosniff");
      res.send(Buffer.from(row.data));
    }));

  app.delete("/trees/:treeId/albums/:albumId/photos/:photoId",
    auth, wrap((req, res) => {
      const { role } = requireRole(req.params.treeId, me(req), "editor");
      const album = albumInTree(req.params.treeId, req.params.albumId, role);
      const info = db.prepare(
        "DELETE FROM album_photos WHERE id=? AND album_id=?")
        .run(req.params.photoId, album.id);
      if (!info.changes) throw notFound("Photo not found");
      db.prepare(`INSERT INTO tombstones (tree_id,entity_id,deleted_at)
        VALUES (?,?,?) ON CONFLICT(tree_id,entity_id)
        DO UPDATE SET deleted_at=excluded.deleted_at`)
        .run(req.params.treeId, req.params.photoId, now());
      res.json({ ok: true });
    }));


  // ---------- family events (event-wise albums) ----------
  const EVENT_TYPES = ["wedding","birthday","gathering","reunion","religious","other"];
  const familyEventMediaOut = (treeId: string, eventId: string, r: any) => ({
    id: r.id, kind: r.kind, mimeType: r.mime_type, caption: r.caption,
    uploadedBy: r.uploaded_by,
    url: r.url ?? `/trees/${treeId}/events/${eventId}/media/${r.id}/download`,
    createdAt: r.created_at, updatedAt: r.updated_at,
  });
  const familyEventOut = (e: any) => ({
    id: e.id, title: e.title, type: e.type, date: e.date, place: e.place,
    description: e.description, hostMemberId: e.host_member_id,
    createdBy: e.created_by, inviteAll: e.invite_all === 1,
    invitedMemberIds: JSON.parse(e.invited_member_ids ?? "[]"),
    rsvps: Object.fromEntries(db.prepare(
      "SELECT member_key, value FROM event_rsvps WHERE event_id=?")
      .all(e.id).map((r: any) => [r.member_key, r.value])),
    media: db.prepare("SELECT * FROM event_media WHERE event_id=? ORDER BY created_at")
      .all(e.id).map((r: any) => familyEventMediaOut(e.tree_id, e.id, r)),
    createdAt: e.created_at, updatedAt: e.updated_at,
  });
  function eventInTree(treeId: string, eventId: string) {
    const event = db.prepare("SELECT * FROM family_events WHERE id=? AND tree_id=?")
      .get(eventId, treeId);
    if (!event) throw notFound("Event not found");
    return event;
  }
  const eventFields = (body: any, cur?: any) => ({
    title: body?.title !== undefined ? reqString(body.title, "title", 200) : cur.title,
    type: EVENT_TYPES.includes(body?.type) ? body.type : (cur?.type ?? "gathering"),
    date: body?.date !== undefined ? (body.date ? optString(body.date, "date", 40) : null) : (cur?.date ?? null),
    place: body?.place !== undefined ? optString(body.place, "place", 300) : (cur?.place ?? ""),
    description: body?.description !== undefined ? optString(body.description, "description", 2000) : (cur?.description ?? ""),
    hostMemberId: body?.hostMemberId !== undefined ? (body.hostMemberId ? optString(body.hostMemberId, "hostMemberId", 100) : null) : (cur?.host_member_id ?? null),
    inviteAll: body?.inviteAll !== undefined ? !!body.inviteAll : (cur ? cur.invite_all === 1 : true),
    invitedMemberIds: Array.isArray(body?.invitedMemberIds)
      ? body.invitedMemberIds.map((x: any) => String(x).slice(0, 100))
      : JSON.parse(cur?.invited_member_ids ?? "[]"),
  });

  app.get("/trees/:treeId/events", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const rows = db.prepare(
      "SELECT * FROM family_events WHERE tree_id=? ORDER BY date").all(req.params.treeId);
    res.json({ events: rows.map(familyEventOut) });
  }));

  app.post("/trees/:treeId/events", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const f = eventFields({ ...req.body, title: reqString(req.body?.title, "title", 200) });
    const id = typeof req.body?.id === "string" && req.body.id ? req.body.id : crypto.randomUUID();
    const ts = now();
    const existed = db.prepare("SELECT id FROM family_events WHERE id=?").get(id);
    db.prepare(`INSERT INTO family_events
      (id,tree_id,title,type,date,place,description,host_member_id,created_by,
       created_by_user,invite_all,invited_member_ids,created_at,updated_at)
      VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)
      ON CONFLICT(id) DO UPDATE SET title=excluded.title,type=excluded.type,
        date=excluded.date,place=excluded.place,description=excluded.description,
        host_member_id=excluded.host_member_id,invite_all=excluded.invite_all,
        invited_member_ids=excluded.invited_member_ids,updated_at=excluded.updated_at`)
      .run(id, req.params.treeId, f.title, f.type, f.date, f.place, f.description,
           f.hostMemberId, me(req).name, me(req).id, f.inviteAll ? 1 : 0,
           JSON.stringify(f.invitedMemberIds), ts, ts);
    if (!existed) notifyFamily(req.params.treeId, me(req).id, "family_event", f.title, f.title, id);
    res.status(201).json({ event: familyEventOut(eventInTree(req.params.treeId, id)) });
  }));

  app.put("/trees/:treeId/events/:eventId", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const cur = eventInTree(req.params.treeId, req.params.eventId);
    const f = eventFields(req.body, cur);
    db.prepare(`UPDATE family_events SET title=?,type=?,date=?,place=?,description=?,
      host_member_id=?,invite_all=?,invited_member_ids=?,updated_at=? WHERE id=?`)
      .run(f.title, f.type, f.date, f.place, f.description, f.hostMemberId,
           f.inviteAll ? 1 : 0, JSON.stringify(f.invitedMemberIds), now(), cur.id);
    res.json({ event: familyEventOut(eventInTree(req.params.treeId, cur.id)) });
  }));

  app.delete("/trees/:treeId/events/:eventId", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const event = eventInTree(req.params.treeId, req.params.eventId);
    db.prepare("DELETE FROM family_events WHERE id=?").run(event.id);
    db.prepare(`INSERT INTO tombstones (tree_id,entity_id,deleted_at) VALUES (?,?,?)
      ON CONFLICT(tree_id,entity_id) DO UPDATE SET deleted_at=excluded.deleted_at`)
      .run(req.params.treeId, event.id, now());
    res.json({ ok: true, deletedEventId: event.id });
  }));

  // RSVP: any family member (viewer+) answers for their bound profile
  // (or their user id when unbound).
  app.post("/trees/:treeId/events/:eventId/rsvp", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "viewer");
    const event = eventInTree(req.params.treeId, req.params.eventId);
    const value = req.body?.value;
    if (!["going", "maybe", "cant", ""].includes(value)) throw bad("value must be going, maybe, cant or empty");
    const bound = db.prepare("SELECT id FROM members WHERE linked_user_id=? AND tree_id=?")
      .get(me(req).id, req.params.treeId);
    const key = typeof req.body?.memberKey === "string" && req.body.memberKey
      ? req.body.memberKey.slice(0, 100) : (bound?.id ?? me(req).id);
    if (value === "") {
      db.prepare("DELETE FROM event_rsvps WHERE event_id=? AND member_key=?").run(event.id, key);
    } else {
      db.prepare(`INSERT INTO event_rsvps (event_id,member_key,value,updated_at) VALUES (?,?,?,?)
        ON CONFLICT(event_id,member_key) DO UPDATE SET value=excluded.value, updated_at=excluded.updated_at`)
        .run(event.id, key, value, now());
    }
    db.prepare("UPDATE family_events SET updated_at=? WHERE id=?").run(now(), event.id);
    notifyFamily(req.params.treeId, me(req).id, "event_rsvp", event.title, me(req).name, event.id);
    res.json({ event: familyEventOut(eventInTree(req.params.treeId, event.id)) });
  }));

  app.post("/trees/:treeId/events/:eventId/media", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const event = eventInTree(req.params.treeId, req.params.eventId);
    const caption = optString(req.body?.caption, "caption", 500);
    const kind = req.body?.kind === "video" ? "video" : "image";
    const id = typeof req.body?.id === "string" && req.body.id ? req.body.id : crypto.randomUUID();
    let data: Buffer | null = null;
    let url: string | null = null;
    let mimeType = kind === "video" ? "video/mp4" : "image/jpeg";
    if (req.body?.dataBase64) {
      mimeType = reqString(req.body.mimeType ?? mimeType, "mimeType", 60).toLowerCase();
      const allowed = kind === "video"
        ? ["video/mp4", "video/quicktime", "video/webm"]
        : ["image/jpeg", "image/png", "image/webp"];
      if (!allowed.includes(mimeType)) throw bad(`mimeType must be one of ${allowed.join(", ")}`);
      data = Buffer.from(reqString(req.body.dataBase64, "dataBase64", 36_000_000), "base64");
      if (data.length < 100) throw bad("media data is too small");
      if (data.length > 25_000_000) throw bad("media must be at most 25 MB");
      const isJpeg = data[0] === 0xff && data[1] === 0xd8;
      const isPng = data.subarray(0, 8).equals(Buffer.from([137,80,78,71,13,10,26,10]));
      const isWebp = data.subarray(0, 4).toString() === "RIFF" && data.subarray(8, 12).toString() === "WEBP";
      const isMp4 = data.subarray(4, 8).toString() === "ftyp";
      const isWebm = data[0] === 0x1a && data[1] === 0x45 && data[2] === 0xdf && data[3] === 0xa3;
      const ok = kind === "video" ? (isMp4 || isWebm)
        : (mimeType === "image/jpeg" ? isJpeg : mimeType === "image/png" ? isPng : isWebp);
      if (!ok) throw bad("media bytes do not match kind/mimeType");
    } else if (req.body?.url) {
      url = reqString(req.body.url, "url", 2000);
      if (req.body?.mimeType) mimeType = reqString(req.body.mimeType, "mimeType", 60).toLowerCase();
    } else {
      throw bad("dataBase64 or url is required");
    }
    const ts = now();
    db.prepare(`INSERT INTO event_media
      (id,event_id,tree_id,kind,caption,uploaded_by,uploaded_by_user,mime_type,data,url,created_at,updated_at)
      VALUES (?,?,?,?,?,?,?,?,?,?,?,?)
      ON CONFLICT(id) DO UPDATE SET caption=excluded.caption,kind=excluded.kind,
        mime_type=excluded.mime_type,data=excluded.data,url=excluded.url,updated_at=excluded.updated_at`)
      .run(id, event.id, req.params.treeId, kind, caption, me(req).name,
           me(req).id, mimeType, data, url, ts, ts);
    db.prepare("UPDATE family_events SET updated_at=? WHERE id=?").run(ts, event.id);
    notifyFamily(req.params.treeId, me(req).id, "event_media", event.title, event.title, event.id);
    const row = db.prepare("SELECT * FROM event_media WHERE id=?").get(id);
    res.status(201).json({ media: familyEventMediaOut(req.params.treeId, event.id, row) });
  }));

  app.get("/trees/:treeId/events/:eventId/media/:mediaId/download",
    auth, wrap((req, res) => {
      requireRole(req.params.treeId, me(req), "viewer");
      const event = eventInTree(req.params.treeId, req.params.eventId);
      const row = db.prepare("SELECT * FROM event_media WHERE id=? AND event_id=?")
        .get(req.params.mediaId, event.id);
      if (!row) throw notFound("Media not found");
      if (!row.data && row.url) return res.redirect(row.url);
      const ext = row.kind === "video" ? "mp4" : "jpg";
      res.setHeader("Content-Type", row.mime_type);
      res.setHeader("Content-Disposition",
        `attachment; filename="family-event-${row.id}.${ext}"`);
      res.setHeader("X-Content-Type-Options", "nosniff");
      res.send(Buffer.from(row.data));
    }));

  app.delete("/trees/:treeId/events/:eventId/media/:mediaId",
    auth, wrap((req, res) => {
      requireRole(req.params.treeId, me(req), "editor");
      const event = eventInTree(req.params.treeId, req.params.eventId);
      const info = db.prepare("DELETE FROM event_media WHERE id=? AND event_id=?")
        .run(req.params.mediaId, event.id);
      if (!info.changes) throw notFound("Media not found");
      db.prepare(`INSERT INTO tombstones (tree_id,entity_id,deleted_at) VALUES (?,?,?)
        ON CONFLICT(tree_id,entity_id) DO UPDATE SET deleted_at=excluded.deleted_at`)
        .run(req.params.treeId, req.params.mediaId, now());
      res.json({ ok: true });
    }));

  // ---------- notifications ----------
  app.get("/notifications", auth, wrap((req, res) => {
    const rows = db.prepare(
      "SELECT * FROM notifications WHERE user_id=? ORDER BY created_at DESC LIMIT 200"
    ).all(me(req).id);
    res.json({ notifications: rows.map((n: any) => ({
      id: n.id, kind: n.kind, title: n.title, body: n.body,
      memberId: n.member_id, memberName: n.member_name,
      read: n.read === 1, createdAt: n.created_at,
    })) });
  }));

  app.post("/notifications/read", auth, wrap((req, res) => {
    if (req.body?.id) {
      db.prepare("UPDATE notifications SET read=1 WHERE id=? AND user_id=?")
        .run(String(req.body.id), me(req).id);
    } else {
      db.prepare("UPDATE notifications SET read=1 WHERE user_id=?")
        .run(me(req).id);
    }
    res.json({ ok: true });
  }));

  // ---------- offline sync ----------
  const clientMember = (m: any) => ({
    id: m.id, name: m.name, gender: m.gender,
    birthDate: m.birth_date, deathDate: m.death_date, notes: m.notes,
    fatherId: JSON.parse(m.parent_ids)[0] ?? null,
    motherId: JSON.parse(m.parent_ids)[1] ?? null,
    spouseId: JSON.parse(m.spouse_ids)[0] ?? null,
    photoUrl: m.photo_url ?? null,
    photoUrls: JSON.parse(m.photo_urls ?? "[]"),
    birthPlace: m.birth_place ?? "", deathPlace: m.death_place ?? "",
    livingCity: m.living_city ?? "", livingCountry: m.living_country ?? "",
    showOnMap: m.show_on_map === 1, occupation: m.occupation ?? "",
    marriageDate: m.marriage_date ?? null, events: [], memories: [],
    updatedAt: m.updated_at,
  });
  const fullTree = (tree: any, role: Role) => ({
    id: tree.id, name: tree.name, discoverable: !!tree.discoverable,
    hideLiving: tree.hide_living === undefined ? true : !!tree.hide_living,
    updatedAt: tree.updated_at,
    members: listMembers(tree.id).map(clientMember),
    events: db.prepare("SELECT * FROM family_events WHERE tree_id=? ORDER BY date")
      .all(tree.id).map(familyEventOut),
    albums: db.prepare("SELECT * FROM albums WHERE tree_id=? ORDER BY created_at")
      .all(tree.id)
      .filter((a: any) => role !== "viewer" || a.visibility === "family")
      .map((a: any) => albumOut(a, role)),
    tombstones: Object.fromEntries(
      db.prepare("SELECT entity_id, deleted_at FROM tombstones WHERE tree_id=?")
        .all(tree.id).map((t: any) => [t.entity_id, t.deleted_at])),
  });

  app.get("/trees/:treeId/full", auth, wrap((req, res) => {
    const { tree, role } = requireRole(req.params.treeId, me(req), "viewer");
    res.json({ tree: fullTree(tree, role), role });
  }));

  /// POST /trees/:id/sync — the offline queue flush. Last-write-wins
  /// per member/album by updatedAt; tombstones delete unless edited
  /// after deletion. Creates the family (with the client id) when the
  /// user has none yet. Returns the merged tree + conflict count.
  app.post("/trees/:treeId/sync", auth, wrap((req, res) => {
    const treeId = req.params.treeId;
    const incoming = req.body?.tree ?? {};
    let tree = db.prepare("SELECT * FROM trees WHERE id=?").get(treeId);
    if (!tree) {
      assertNoFamily(me(req));
      const ts = now();
      db.prepare(`INSERT INTO trees
        (id,owner_id,name,description,discoverable,hide_living,created_at,updated_at)
        VALUES (?,?,?,?,?,?,?,?)`)
        .run(treeId, me(req).id,
             reqString(incoming.name ?? "My family", "name", 200), "",
             incoming.discoverable ? 1 : 0,
             incoming.hideLiving === false ? 0 : 1, ts, ts);
      bindFamily(me(req), treeId);
      tree = db.prepare("SELECT * FROM trees WHERE id=?").get(treeId);
    }
    const { role } = requireRole(treeId, me(req), "editor");
    let conflicts = 0;
    const dateOnly = (v: any) =>
      typeof v === "string" && v.length >= 10 ? v.slice(0, 10) : null;
    db.exec("BEGIN");
    try {
      // Tombstones first (newest deletion wins).
      for (const [entityId, deletedAt] of
          Object.entries(incoming.tombstones ?? {})) {
        db.prepare(`INSERT INTO tombstones (tree_id,entity_id,deleted_at)
          VALUES (?,?,?) ON CONFLICT(tree_id,entity_id) DO UPDATE SET
          deleted_at=MAX(tombstones.deleted_at, excluded.deleted_at)`)
          .run(treeId, entityId, String(deletedAt));
      }
      const tomb = new Map<string, string>(
        db.prepare("SELECT entity_id, deleted_at FROM tombstones WHERE tree_id=?")
          .all(treeId).map((t: any) => [t.entity_id, t.deleted_at]));
      const isDeleted = (id: string, updatedAt?: string | null) => {
        const at = tomb.get(id);
        return !!at && (!updatedAt || at > updatedAt);
      };
      // Members LWW.
      const memberIds = new Set(listMembers(treeId).map((m: any) => m.id));
      for (const m of (incoming.members ?? [])) {
        if (!m || typeof m.id !== "string" || !m.name) continue;
        if (isDeleted(m.id, m.updatedAt)) continue;
        const existing = db.prepare(
          "SELECT * FROM members WHERE id=? AND tree_id=?").get(m.id, treeId);
        if (existing && existing.updated_at > (m.updatedAt ?? "")) {
          conflicts++;
          continue;
        }
        if (existing) conflicts++;
        const parentIds = [m.fatherId, m.motherId].filter(Boolean);
        const spouseIds = m.spouseId ? [m.spouseId] : [];
        const values = [
          reqString(m.name, "name", 200), normGender(m.gender),
          dateOnly(m.birthDate), dateOnly(m.deathDate),
          optString(m.notes, "notes", 5000),
          JSON.stringify(parentIds), JSON.stringify(spouseIds),
          m.photoUrl ? optString(m.photoUrl, "photoUrl", 600000) : null,
          JSON.stringify(Array.isArray(m.photoUrls) ? m.photoUrls : []),
          optString(m.birthPlace, "birthPlace", 300),
          optString(m.deathPlace, "deathPlace", 300),
          optString(m.occupation, "occupation", 300),
          dateOnly(m.marriageDate),
          optString(m.livingCity, "livingCity", 120),
          optString(m.livingCountry, "livingCountry", 120),
          m.showOnMap ? 1 : 0,
          m.updatedAt ?? now(),
        ];
        if (existing) {
          db.prepare(`UPDATE members SET name=?,gender=?,birth_date=?,
            death_date=?,notes=?,parent_ids=?,spouse_ids=?,photo_url=?,
            photo_urls=?,birth_place=?,death_place=?,occupation=?,
            marriage_date=?,living_city=?,living_country=?,show_on_map=?,
            updated_at=? WHERE id=?`).run(...values, m.id);
        } else {
          db.prepare(`INSERT INTO members (id,tree_id,name,gender,birth_date,
            death_date,notes,parent_ids,spouse_ids,photo_url,photo_urls,
            birth_place,death_place,occupation,marriage_date,living_city,
            living_country,show_on_map,created_at,updated_at)
            VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`)
            .run(m.id, treeId, ...values.slice(0, 16), now(), values[16]);
          notifyFamily(treeId, me(req).id, "new_member",
            String(m.name), String(m.name), m.id);
        }
        memberIds.add(m.id);
      }
      // Albums LWW (metadata + photo captions/urls; binary uploads go
      // through the album photo endpoint).
      for (const a of (incoming.albums ?? [])) {
        if (!a || typeof a.id !== "string" || !a.title) continue;
        if (isDeleted(a.id, a.updatedAt)) continue;
        const existing = db.prepare(
          "SELECT * FROM albums WHERE id=? AND tree_id=?").get(a.id, treeId);
        if (existing && existing.updated_at > (a.updatedAt ?? "")) {
          conflicts++;
        } else {
          db.prepare(`INSERT INTO albums (id,tree_id,title,description,
              visibility,created_by,created_by_user,created_at,updated_at)
            VALUES (?,?,?,?,?,?,?,?,?)
            ON CONFLICT(id) DO UPDATE SET title=excluded.title,
              description=excluded.description,
              visibility=excluded.visibility,
              updated_at=excluded.updated_at`)
            .run(a.id, treeId, reqString(a.title, "title", 200),
                 optString(a.description, "description", 2000),
                 a.visibility === "editors" ? "editors" : "family",
                 optString(a.createdBy, "createdBy", 200), me(req).id,
                 a.createdAt ?? now(), a.updatedAt ?? now());
        }
        for (const p of (a.photos ?? [])) {
          if (!p || typeof p.id !== "string") continue;
          if (isDeleted(p.id, p.updatedAt)) continue;
          const existingPhoto = db.prepare(
            "SELECT id FROM album_photos WHERE id=?").get(p.id);
          if (existingPhoto) continue;
          // Data URIs stay client-side until uploaded as binary; only
          // server/asset/http urls are stored here.
          if (typeof p.url !== "string" || p.url.startsWith("data:")) continue;
          db.prepare(`INSERT INTO album_photos (id,album_id,tree_id,caption,
              uploaded_by,uploaded_by_user,mime_type,data,url,created_at,updated_at)
            VALUES (?,?,?,?,?,?,?,?,?,?,?)`)
            .run(p.id, a.id, treeId, optString(p.caption, "caption", 500),
                 optString(p.uploadedBy, "uploadedBy", 200), me(req).id,
                 "image/jpeg", null, p.url,
                 p.createdAt ?? now(), p.updatedAt ?? now());
        }
      }

      // Events LWW (metadata; media union; RSVP union).
      for (const e of (incoming.events ?? [])) {
        if (!e || typeof e.id !== "string" || !e.title) continue;
        if (isDeleted(e.id, e.updatedAt)) continue;
        const existing = db.prepare(
          "SELECT * FROM family_events WHERE id=? AND tree_id=?").get(e.id, treeId);
        if (existing && existing.updated_at > (e.updatedAt ?? "")) {
          conflicts++;
        } else {
          const f = eventFields(e, existing);
          db.prepare(`INSERT INTO family_events (id,tree_id,title,type,date,place,
              description,host_member_id,created_by,created_by_user,invite_all,
              invited_member_ids,created_at,updated_at)
            VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)
            ON CONFLICT(id) DO UPDATE SET title=excluded.title,type=excluded.type,
              date=excluded.date,place=excluded.place,description=excluded.description,
              host_member_id=excluded.host_member_id,invite_all=excluded.invite_all,
              invited_member_ids=excluded.invited_member_ids,updated_at=excluded.updated_at`)
            .run(e.id, treeId, f.title, f.type, f.date, f.place, f.description,
                 f.hostMemberId, optString(e.createdBy, "createdBy", 200), me(req).id,
                 f.inviteAll ? 1 : 0, JSON.stringify(f.invitedMemberIds),
                 e.createdAt ?? now(), e.updatedAt ?? now());
          if (!existing) notifyFamily(treeId, me(req).id, "family_event", f.title, f.title, e.id);
        }
        for (const [key, value] of Object.entries(e.rsvps ?? {})) {
          if (!["going","maybe","cant"].includes(String(value))) continue;
          db.prepare(`INSERT INTO event_rsvps (event_id,member_key,value,updated_at)
            VALUES (?,?,?,?) ON CONFLICT(event_id,member_key)
            DO UPDATE SET value=excluded.value, updated_at=excluded.updated_at`)
            .run(e.id, String(key).slice(0,100), String(value), e.updatedAt ?? now());
        }
        for (const m of (e.media ?? [])) {
          if (!m || typeof m.id !== "string") continue;
          if (isDeleted(m.id, m.updatedAt)) continue;
          if (db.prepare("SELECT id FROM event_media WHERE id=?").get(m.id)) continue;
          if (typeof m.url !== "string" || m.url.startsWith("data:") || !m.url) continue;
          db.prepare(`INSERT INTO event_media (id,event_id,tree_id,kind,caption,
              uploaded_by,uploaded_by_user,mime_type,data,url,created_at,updated_at)
            VALUES (?,?,?,?,?,?,?,?,?,?,?,?)`)
            .run(m.id, e.id, treeId, m.kind === "video" ? "video" : "image",
                 optString(m.caption, "caption", 500),
                 optString(m.uploadedBy, "uploadedBy", 200), me(req).id,
                 optString(m.mimeType, "mimeType", 60) || "image/jpeg",
                 null, m.url, m.createdAt ?? now(), m.updatedAt ?? now());
        }
      }
      // Apply tombstone deletions.
      for (const [entityId, deletedAt] of tomb) {
        const member = db.prepare(
          "SELECT updated_at FROM members WHERE id=? AND tree_id=?")
          .get(entityId, treeId);
        if (member && deletedAt > member.updated_at) {
          db.prepare("DELETE FROM members WHERE id=?").run(entityId);
        }
        const album = db.prepare(
          "SELECT updated_at FROM albums WHERE id=? AND tree_id=?")
          .get(entityId, treeId);
        if (album && deletedAt > album.updated_at) {
          db.prepare("DELETE FROM albums WHERE id=?").run(entityId);
        }
        db.prepare("DELETE FROM album_photos WHERE id=? AND tree_id=? AND updated_at<?")
          .run(entityId, treeId, deletedAt);
        const event = db.prepare(
          "SELECT updated_at FROM family_events WHERE id=? AND tree_id=?")
          .get(entityId, treeId);
        if (event && deletedAt > event.updated_at) {
          db.prepare("DELETE FROM family_events WHERE id=?").run(entityId);
        }
        db.prepare("DELETE FROM event_media WHERE id=? AND tree_id=? AND updated_at<?")
          .run(entityId, treeId, deletedAt);
      }
      if (incoming.name && (incoming.updatedAt ?? "") >= tree.updated_at) {
        db.prepare("UPDATE trees SET name=?, updated_at=? WHERE id=?")
          .run(reqString(incoming.name, "name", 200), now(), treeId);
      } else {
        db.prepare("UPDATE trees SET updated_at=? WHERE id=?")
          .run(now(), treeId);
      }
      db.exec("COMMIT");
    } catch (e) { db.exec("ROLLBACK"); throw e; }
    const updated = db.prepare("SELECT * FROM trees WHERE id=?").get(treeId);
    res.json({ ok: true, conflicts, tree: fullTree(updated, role),
               syncedAt: now() });
  }));

  // ---------- errors ----------
  app.use((_req, _res, next) => next(notFound("Route not found")));
  app.use((err: any, _req: Request, res: Response, _next: NextFunction) => {
    if (err instanceof ApiError) return res.status(err.status).json({ error: { code: err.code, message: err.message } });
    if (err?.type === "entity.parse.failed") return res.status(400).json({ error: { code: "invalid_json", message: "Request body is not valid JSON" } });
    console.error(err);
    res.status(500).json({ error: { code: "internal_error", message: "Internal server error" } });
  });

  (app as any).db = db;
  return app;
}
