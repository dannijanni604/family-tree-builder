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
  `);
  return db;
}

export const now = () => new Date().toISOString();
