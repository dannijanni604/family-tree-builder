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
const userOut = (u: any) => ({ id: u.id, email: u.email, name: u.name, createdAt: u.created_at });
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
  app.use(express.json({ limit: "2mb" }));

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

  // ---------- access control ----------
  function treeAccess(treeId: string, user: any): { tree: any; role: Role } {
    const tree = db.prepare("SELECT * FROM trees WHERE id = ?").get(treeId);
    if (!tree) throw notFound("Tree not found");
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
    return { name, gender, birthDate, deathDate, notes, parentIds, spouseIds };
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
    // claim any pending shares invited to this email
    db.prepare("UPDATE shares SET user_id = ? WHERE email = ? AND user_id IS NULL").run(user.id, email);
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
    res.json({ trees: rows.map((t: any) => treeOut(t, t.role, t.mc)) });
  });

  app.post("/trees", auth, wrap((req, res) => {
    const name = reqString(req.body?.name, "name", 200);
    const description = optString(req.body?.description, "description", 2000);
    const t = { id: crypto.randomUUID(), owner_id: me(req).id, name, description, created_at: now(), updated_at: now() };
    db.prepare("INSERT INTO trees (id,owner_id,name,description,created_at,updated_at) VALUES (?,?,?,?,?,?)")
      .run(t.id, t.owner_id, t.name, t.description, t.created_at, t.updated_at);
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
    const treeId = crypto.randomUUID();
    const idMap = new Map<string, string>();
    for (const m of membersIn) if (m && typeof m.id === "string") idMap.set(m.id, crypto.randomUUID());
    db.exec("BEGIN");
    try {
      const ts = now();
      db.prepare("INSERT INTO trees (id,owner_id,name,description,created_at,updated_at) VALUES (?,?,?,?,?,?)")
        .run(treeId, me(req).id, name, description, ts, ts);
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
    const tree = db.prepare("SELECT * FROM trees WHERE id = ?").get(treeId);
    res.status(201).json({ tree: treeOut(tree, "owner", memberCount(treeId)), members: listMembers(treeId).map(memberOut) });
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
    db.prepare("DELETE FROM trees WHERE id = ?").run(tree.id); // members/shares cascade
    res.json({ ok: true, deletedTreeId: tree.id });
  }));

  // ---------- members ----------
  app.get("/trees/:treeId/members", auth, wrap((req, res) => {
    const { tree, role } = requireRole(req.params.treeId, me(req), "viewer");
    let members = listMembers(req.params.treeId).map(memberOut);
    if (role === "viewer" && tree.hide_living) {
      members = members.map((m: any) => (!m.deathDate && m.linkedUserId !== me(req).id)
        ? { ...m, birthDate: null, notes: "", privacyMasked: true } : m);
    }
    res.json({ members });
  }));

  app.post("/trees/:treeId/members", auth, wrap((req, res) => {
    requireRole(req.params.treeId, me(req), "editor");
    const v = validateMemberBody(req.body ?? {}, req.params.treeId);
    const m = { id: crypto.randomUUID(), created_at: now(), updated_at: now() };
    db.prepare(`INSERT INTO members (id,tree_id,name,gender,birth_date,death_date,notes,parent_ids,spouse_ids,created_at,updated_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?)`)
      .run(m.id, req.params.treeId, v.name, v.gender, v.birthDate, v.deathDate, v.notes,
           JSON.stringify(v.parentIds), JSON.stringify(v.spouseIds), m.created_at, m.updated_at);
    db.prepare("UPDATE trees SET updated_at=? WHERE id=?").run(now(), req.params.treeId);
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
    db.prepare(`UPDATE members SET name=?,gender=?,birth_date=?,death_date=?,notes=?,parent_ids=?,spouse_ids=?,updated_at=? WHERE id=?`)
      .run(v.name, v.gender, v.birthDate, v.deathDate, v.notes, JSON.stringify(v.parentIds), JSON.stringify(v.spouseIds), now(), existing.id);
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
    const invitee = db.prepare("SELECT id FROM users WHERE email = ?").get(email);
    const existing = db.prepare("SELECT * FROM shares WHERE tree_id=? AND email=?").get(tree.id, email);
    if (existing) {
      db.prepare("UPDATE shares SET role=?, user_id=? WHERE id=?").run(role, invitee?.id ?? existing.user_id, existing.id);
      return res.json({ share: shareOut(db.prepare("SELECT * FROM shares WHERE id=?").get(existing.id)) });
    }
    const share = { id: crypto.randomUUID(), created_at: now() };
    db.prepare("INSERT INTO shares (id,tree_id,email,user_id,role,created_at) VALUES (?,?,?,?,?,?)")
      .run(share.id, tree.id, email, invitee?.id ?? null, role, share.created_at);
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
