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
  `);
  return db;
}

export const now = () => new Date().toISOString();
