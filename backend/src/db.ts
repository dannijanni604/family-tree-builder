import fs from "fs";
import path from "path";
// Built-in SQLite (Node >= 22.5). Real SQLite file, zero native compilation,
// unlike better-sqlite3 which needs a prebuild/toolchain per Node version.
// eslint-disable-next-line @typescript-eslint/no-var-requires
const { DatabaseSync } = require("node:sqlite");

export type Db = any;

export function openDb(dbPath: string): Db {
  if (dbPath !== ":memory:") {
    fs.mkdirSync(path.dirname(path.resolve(dbPath)), { recursive: true });
  }
  const db = new DatabaseSync(dbPath);
  db.exec(`
    PRAGMA journal_mode = WAL;
    PRAGMA foreign_keys = ON;
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      email TEXT NOT NULL UNIQUE,
      name TEXT NOT NULL,
      password_hash TEXT NOT NULL,
      created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS trees (
      id TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      name TEXT NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS members (
      id TEXT PRIMARY KEY,
      tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      name TEXT NOT NULL,
      gender TEXT NOT NULL DEFAULT 'unknown',
      birth_date TEXT,
      death_date TEXT,
      notes TEXT NOT NULL DEFAULT '',
      parent_ids TEXT NOT NULL DEFAULT '[]',
      spouse_ids TEXT NOT NULL DEFAULT '[]',
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS shares (
      id TEXT PRIMARY KEY,
      tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      email TEXT NOT NULL,
      user_id TEXT REFERENCES users(id) ON DELETE SET NULL,
      role TEXT NOT NULL CHECK (role IN ('viewer','editor')),
      created_at TEXT NOT NULL,
      UNIQUE(tree_id, email)
    );
    CREATE INDEX IF NOT EXISTS idx_trees_owner ON trees(owner_id);
    CREATE INDEX IF NOT EXISTS idx_members_tree ON members(tree_id);
    CREATE INDEX IF NOT EXISTS idx_shares_tree ON shares(tree_id);
    CREATE INDEX IF NOT EXISTS idx_shares_email ON shares(email);
    CREATE TABLE IF NOT EXISTS invite_codes (
      id TEXT PRIMARY KEY,
      tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      code_hash TEXT NOT NULL UNIQUE,
      role TEXT NOT NULL CHECK (role IN ('viewer','editor')),
      max_uses INTEGER NOT NULL DEFAULT 1,
      uses INTEGER NOT NULL DEFAULT 0,
      expires_at TEXT,
      revoked INTEGER NOT NULL DEFAULT 0,
      created_by TEXT NOT NULL REFERENCES users(id),
      created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS link_requests (
      id TEXT PRIMARY KEY,
      requester_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      source_tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      source_member_id TEXT NOT NULL,
      target_tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      target_member_id TEXT NOT NULL,
      kind TEXT NOT NULL DEFAULT 'common_ancestor',
      message TEXT NOT NULL DEFAULT '',
      status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','accepted','rejected')),
      created_at TEXT NOT NULL,
      responded_at TEXT
    );
    CREATE TABLE IF NOT EXISTS member_links (
      id TEXT PRIMARY KEY,
      tree_a TEXT NOT NULL, member_a TEXT NOT NULL,
      tree_b TEXT NOT NULL, member_b TEXT NOT NULL,
      created_at TEXT NOT NULL,
      UNIQUE(tree_a, member_a, tree_b, member_b)
    );
    CREATE INDEX IF NOT EXISTS idx_invite_tree ON invite_codes(tree_id);
    CREATE INDEX IF NOT EXISTS idx_link_req_target ON link_requests(target_tree_id, status);
    CREATE INDEX IF NOT EXISTS idx_link_req_requester ON link_requests(requester_id);
  `);
  // Additive migrations for existing databases.
  const cols = (table: string) =>
    new Set((db.prepare(`PRAGMA table_info(${table})`).all() as any[]).map((c) => c.name));
  const treeCols = cols("trees");
  if (!treeCols.has("discoverable")) db.exec("ALTER TABLE trees ADD COLUMN discoverable INTEGER NOT NULL DEFAULT 0");
  if (!treeCols.has("hide_living")) db.exec("ALTER TABLE trees ADD COLUMN hide_living INTEGER NOT NULL DEFAULT 1");
  const memberCols = cols("members");
  if (!memberCols.has("linked_user_id")) db.exec("ALTER TABLE members ADD COLUMN linked_user_id TEXT REFERENCES users(id) ON DELETE SET NULL");
  for (const [col, ddl] of [
    ["photo_url", "TEXT"], ["photo_urls", "TEXT NOT NULL DEFAULT '[]'"],
    ["birth_place", "TEXT NOT NULL DEFAULT ''"], ["death_place", "TEXT NOT NULL DEFAULT ''"],
    ["occupation", "TEXT NOT NULL DEFAULT ''"], ["marriage_date", "TEXT"],
    ["living_city", "TEXT NOT NULL DEFAULT ''"], ["living_country", "TEXT NOT NULL DEFAULT ''"],
    ["show_on_map", "INTEGER NOT NULL DEFAULT 0"],
  ] as const) {
    if (!memberCols.has(col)) db.exec(`ALTER TABLE members ADD COLUMN ${col} ${ddl}`);
  }
  db.exec(`
    CREATE TABLE IF NOT EXISTS life_events (
      id TEXT PRIMARY KEY, tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      member_id TEXT NOT NULL REFERENCES members(id) ON DELETE CASCADE,
      title TEXT NOT NULL, date TEXT, place TEXT NOT NULL DEFAULT '',
      description TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS memories (
      id TEXT PRIMARY KEY, tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      member_id TEXT NOT NULL REFERENCES members(id) ON DELETE CASCADE,
      title TEXT NOT NULL, body TEXT NOT NULL DEFAULT '', date TEXT, photo_url TEXT,
      created_at TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS media (
      id TEXT PRIMARY KEY, tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      member_id TEXT NOT NULL REFERENCES members(id) ON DELETE CASCADE,
      url TEXT NOT NULL, caption TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL);
    CREATE INDEX IF NOT EXISTS idx_events_tree ON life_events(tree_id, date);
    CREATE INDEX IF NOT EXISTS idx_memories_tree ON memories(tree_id);
    CREATE INDEX IF NOT EXISTS idx_media_member ON media(member_id);
    CREATE TABLE IF NOT EXISTS member_photos (
      id TEXT PRIMARY KEY, tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      member_id TEXT NOT NULL, mime_type TEXT NOT NULL, data BLOB NOT NULL,
      created_at TEXT NOT NULL);
    CREATE INDEX IF NOT EXISTS idx_member_photos_member ON member_photos(tree_id, member_id);
  `);
  // ---- one person, one family ----
  // users.family_tree_id is the family a person belongs to (owned or
  // joined). Migration for databases created before the rule: keep the
  // earliest owned family (else earliest joined), merge people from any
  // other owned families into it so nobody is lost, drop other shares,
  // and clear duplicate profile bindings.
  const userCols = cols("users");
  if (!userCols.has("family_tree_id")) {
    db.exec("ALTER TABLE users ADD COLUMN family_tree_id TEXT REFERENCES trees(id) ON DELETE SET NULL");
  }
  db.exec("PRAGMA foreign_keys = OFF");
  const allUsers = db.prepare("SELECT id, email, family_tree_id FROM users").all() as any[];
  for (const user of allUsers) {
    const owned = db.prepare("SELECT * FROM trees WHERE owner_id=? ORDER BY created_at").all(user.id) as any[];
    const shared = db.prepare(
      "SELECT s.*, t.created_at AS tree_created FROM shares s JOIN trees t ON t.id=s.tree_id WHERE s.user_id=? OR s.email=? ORDER BY s.created_at"
    ).all(user.id, user.email) as any[];
    let keepId: string | null =
      (user.family_tree_id && db.prepare("SELECT id FROM trees WHERE id=?").get(user.family_tree_id)
        ? user.family_tree_id : null) ??
      owned[0]?.id ?? shared[0]?.tree_id ?? null;
    if (keepId) {
      const keepTree = db.prepare("SELECT * FROM trees WHERE id=?").get(keepId);
      // Merge people from other owned families into the kept family
      // when the user owns the kept one; otherwise just drop extras.
      for (const extra of owned) {
        if (extra.id === keepId) continue;
        if (keepTree && keepTree.owner_id === user.id) {
          const idMap = new Map<string, string>();
          const extraMembers = db.prepare("SELECT * FROM members WHERE tree_id=?").all(extra.id) as any[];
          for (const m of extraMembers) {
            const clash = db.prepare("SELECT id FROM members WHERE id=?").get(m.id);
            idMap.set(m.id, clash ? `${m.id}-m${Math.random().toString(36).slice(2, 8)}` : m.id);
          }
          const remap = (json: string) =>
            JSON.stringify((JSON.parse(json) as string[]).map((id) => idMap.get(id)).filter(Boolean));
          for (const m of extraMembers) {
            db.prepare(`UPDATE members SET id=?, tree_id=?, parent_ids=?, spouse_ids=?, linked_user_id=NULL WHERE id=?`)
              .run(idMap.get(m.id), keepId, remap(m.parent_ids), remap(m.spouse_ids), m.id);
            for (const table of ["life_events", "memories", "media"]) {
              try {
                db.prepare(`UPDATE ${table} SET tree_id=?, member_id=? WHERE member_id=?`)
                  .run(keepId, idMap.get(m.id), m.id);
              } catch { /* table may not exist yet on very old DBs */ }
            }
          }
        }
        db.prepare("DELETE FROM trees WHERE id=?").run(extra.id);
      }
      db.prepare("DELETE FROM shares WHERE (user_id=? OR email=?) AND tree_id<>?")
        .run(user.id, user.email, keepId);
      db.prepare("UPDATE users SET family_tree_id=? WHERE id=?").run(keepId, user.id);
    }
  }
  // One bound profile per person: keep the binding inside their family.
  db.exec(`
    UPDATE members SET linked_user_id=NULL
    WHERE linked_user_id IS NOT NULL AND id NOT IN (
      SELECT m.id FROM members m JOIN users u ON u.id=m.linked_user_id
      WHERE u.family_tree_id IS NULL OR m.tree_id=u.family_tree_id
      GROUP BY m.linked_user_id
    );
    CREATE UNIQUE INDEX IF NOT EXISTS idx_trees_one_owner ON trees(owner_id);
    CREATE UNIQUE INDEX IF NOT EXISTS idx_shares_one_user ON shares(user_id) WHERE user_id IS NOT NULL;
    CREATE UNIQUE INDEX IF NOT EXISTS idx_members_one_linked_user ON members(linked_user_id) WHERE linked_user_id IS NOT NULL;
  `);
  db.exec(`
    CREATE TABLE IF NOT EXISTS albums (
      id TEXT PRIMARY KEY, tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      title TEXT NOT NULL, description TEXT NOT NULL DEFAULT '',
      visibility TEXT NOT NULL DEFAULT 'family' CHECK (visibility IN ('family','editors')),
      created_by TEXT NOT NULL DEFAULT '', created_by_user TEXT,
      created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS album_photos (
      id TEXT PRIMARY KEY, album_id TEXT NOT NULL REFERENCES albums(id) ON DELETE CASCADE,
      tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      caption TEXT NOT NULL DEFAULT '', uploaded_by TEXT NOT NULL DEFAULT '',
      uploaded_by_user TEXT, mime_type TEXT NOT NULL DEFAULT 'image/jpeg',
      data BLOB, url TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
    CREATE INDEX IF NOT EXISTS idx_albums_tree ON albums(tree_id);
    CREATE INDEX IF NOT EXISTS idx_album_photos_album ON album_photos(album_id, created_at);
    CREATE TABLE IF NOT EXISTS family_events (
      id TEXT PRIMARY KEY, tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      title TEXT NOT NULL, type TEXT NOT NULL DEFAULT 'gathering',
      date TEXT, place TEXT NOT NULL DEFAULT '', description TEXT NOT NULL DEFAULT '',
      host_member_id TEXT, created_by TEXT NOT NULL DEFAULT '', created_by_user TEXT,
      invite_all INTEGER NOT NULL DEFAULT 1, invited_member_ids TEXT NOT NULL DEFAULT '[]',
      created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS event_media (
      id TEXT PRIMARY KEY, event_id TEXT NOT NULL REFERENCES family_events(id) ON DELETE CASCADE,
      tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      kind TEXT NOT NULL DEFAULT 'image' CHECK (kind IN ('image','video')),
      caption TEXT NOT NULL DEFAULT '', uploaded_by TEXT NOT NULL DEFAULT '',
      uploaded_by_user TEXT, mime_type TEXT NOT NULL DEFAULT 'image/jpeg',
      data BLOB, url TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS event_rsvps (
      event_id TEXT NOT NULL REFERENCES family_events(id) ON DELETE CASCADE,
      member_key TEXT NOT NULL, value TEXT NOT NULL CHECK (value IN ('going','maybe','cant')),
      updated_at TEXT NOT NULL, PRIMARY KEY (event_id, member_key));
    CREATE INDEX IF NOT EXISTS idx_events_tree ON family_events(tree_id, date);
    CREATE INDEX IF NOT EXISTS idx_event_media_event ON event_media(event_id, created_at);
    CREATE TABLE IF NOT EXISTS notifications (
      id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      tree_id TEXT, kind TEXT NOT NULL, title TEXT NOT NULL,
      body TEXT NOT NULL DEFAULT '', member_id TEXT, member_name TEXT NOT NULL DEFAULT '',
      read INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL);
    CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id, read, created_at);
    CREATE TABLE IF NOT EXISTS tombstones (
      tree_id TEXT NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
      entity_id TEXT NOT NULL, deleted_at TEXT NOT NULL,
      PRIMARY KEY (tree_id, entity_id));
  `);
  db.exec("PRAGMA foreign_keys = ON");
  return db;
}

export const now = () => new Date().toISOString();
