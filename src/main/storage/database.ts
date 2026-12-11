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
  `
  CREATE TABLE task_cards (
    id TEXT PRIMARY KEY,
    project_id TEXT NOT NULL REFERENCES projects(id),
    number INTEGER NOT NULL,
    source_chat_id TEXT NOT NULL,
    revision INTEGER NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('pending', 'held', 'running', 'returned', 'cancelled')),
    hold_reason TEXT,
    FOREIGN KEY (project_id, source_chat_id) REFERENCES chats(project_id, id),
    UNIQUE (project_id, number),
    UNIQUE (project_id, id)
  ) STRICT;
  CREATE TABLE task_revisions (
    task_id TEXT NOT NULL,
    revision INTEGER NOT NULL,
    project_id TEXT NOT NULL,
    target_chat_id TEXT NOT NULL,
    title TEXT NOT NULL,
    instructions TEXT NOT NULL,
    acceptance TEXT NOT NULL,
    PRIMARY KEY (task_id, revision),
    FOREIGN KEY (project_id, task_id) REFERENCES task_cards(project_id, id),
    FOREIGN KEY (project_id, target_chat_id) REFERENCES chats(project_id, id)
  ) STRICT;
  CREATE TABLE dispatch_attempts (
    id TEXT PRIMARY KEY,
    project_id TEXT NOT NULL,
    task_id TEXT NOT NULL,
    revision INTEGER NOT NULL,
    confirmed_head TEXT,
    started_at TEXT NOT NULL,
    FOREIGN KEY (project_id, task_id) REFERENCES task_cards(project_id, id),
    FOREIGN KEY (task_id, revision) REFERENCES task_revisions(task_id, revision),
    UNIQUE (project_id, id)
  ) STRICT;
  CREATE INDEX dispatch_task_revision ON dispatch_attempts(task_id, revision);
  CREATE TABLE project_leases (
    project_id TEXT PRIMARY KEY,
    attempt_id TEXT NOT NULL,
    FOREIGN KEY (project_id, attempt_id) REFERENCES dispatch_attempts(project_id, id)
  ) STRICT;
  CREATE TABLE task_results (
    id TEXT PRIMARY KEY,
    attempt_id TEXT NOT NULL UNIQUE REFERENCES dispatch_attempts(id),
    summary TEXT NOT NULL,
    note TEXT NOT NULL,
    recorded_at TEXT NOT NULL
  ) STRICT;
  `,
  `
  DROP INDEX dispatch_task_revision;
  CREATE UNIQUE INDEX dispatch_task_revision ON dispatch_attempts(task_id, revision);
  CREATE TABLE dispatch_confirmations (
    project_id TEXT NOT NULL,
    action_id TEXT NOT NULL,
    task_id TEXT NOT NULL,
    revision INTEGER NOT NULL,
    attempt_id TEXT,
    PRIMARY KEY (project_id, action_id),
    FOREIGN KEY (project_id, task_id) REFERENCES task_cards(project_id, id),
    FOREIGN KEY (task_id, revision) REFERENCES task_revisions(task_id, revision),
    FOREIGN KEY (project_id, attempt_id) REFERENCES dispatch_attempts(project_id, id)
  ) STRICT;
  `,
  `
  ALTER TABLE chats ADD COLUMN codex_storage_namespace TEXT;
  ALTER TABLE chats ADD COLUMN codex_thread_id TEXT
    CHECK ((codex_thread_id IS NULL) = (codex_storage_namespace IS NULL));
  CREATE UNIQUE INDEX chats_codex_session ON chats(codex_storage_namespace, codex_thread_id)
    WHERE codex_thread_id IS NOT NULL;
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
