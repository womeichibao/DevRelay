import { DatabaseSync } from 'node:sqlite'

const migrations = [
  `
  CREATE TABLE projects (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    directory TEXT NOT NULL UNIQUE
  ) STRICT;
  CREATE TABLE roles (
    id TEXT PRIMARY KEY,
    project_id TEXT NOT NULL REFERENCES projects(id),
    kind TEXT NOT NULL CHECK (kind IN ('business', 'developer', 'tester', 'fixer', 'custom')),
    name TEXT NOT NULL COLLATE NOCASE,
    description TEXT NOT NULL,
    read_only INTEGER NOT NULL CHECK (read_only IN (0, 1)),
    UNIQUE (project_id, name),
    UNIQUE (project_id, id)
  ) STRICT;
  CREATE TABLE chats (
    id TEXT PRIMARY KEY,
    project_id TEXT NOT NULL,
    role_id TEXT NOT NULL UNIQUE,
    FOREIGN KEY (project_id, role_id) REFERENCES roles(project_id, id),
    UNIQUE (project_id, id)
  ) STRICT;
  `,
]

export function inTransaction<T>(db: DatabaseSync, work: () => T): T {
  db.exec('BEGIN IMMEDIATE')
  try {
    const result = work()
    db.exec('COMMIT')
    return result
  } catch (error) {
    db.exec('ROLLBACK')
    throw error
  }
}

export function openDatabase(path: string): DatabaseSync {
  const db = new DatabaseSync(path)
  try {
    db.exec('PRAGMA foreign_keys = ON; PRAGMA busy_timeout = 3000; PRAGMA journal_mode = WAL')
    inTransaction(db, () => {
      const version = Number(db.prepare('PRAGMA user_version').get()?.user_version)
      if (version > migrations.length) throw new Error('应用数据需要较新版本的 DevRelay。')
      for (const [index, sql] of migrations.slice(version).entries()) {
        db.exec(sql)
        db.exec(`PRAGMA user_version = ${version + index + 1}`)
      }
    })
    return db
  } catch (error) {
    db.close()
    throw error
  }
}
