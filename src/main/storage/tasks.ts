import { randomUUID } from 'node:crypto'
import type { DatabaseSync } from 'node:sqlite'
import type { DispatchConfirmation, TaskCard, TaskDraft, TaskRef, TaskResult } from '../../shared/task'
import { UserError } from '../application/input'
import type { ActiveDispatch } from '../application/task-workflow'
import { inTransaction } from './database'

type CardRow = Omit<TaskCard, 'result'> & {
  resultId: string | null
  summary: string
  note: string
  confirmedHead: string | null
}

const selectCards = `
  SELECT card.id, number, card.revision, source_chat_id AS sourceChatId, target_chat_id AS targetChatId,
         title, instructions, acceptance, status, hold_reason AS holdReason,
         task_results.id AS resultId, summary, note, confirmed_head AS confirmedHead
  FROM task_cards AS card
  JOIN task_revisions AS revision ON revision.task_id = card.id AND revision.revision = card.revision
  LEFT JOIN dispatch_attempts AS attempt ON attempt.task_id = card.id AND attempt.revision = card.revision
  LEFT JOIN task_results ON task_results.attempt_id = attempt.id
`

function cardWithResult(row: CardRow): TaskCard {
  const { resultId, summary, note, confirmedHead, ...card } = row
  return { ...card, result: resultId ? { id: resultId, summary, note, confirmedHead } : null }
}

export class Tasks {
  constructor(private readonly db: DatabaseSync) {}

  transaction<T>(work: () => T): T {
    return inTransaction(this.db, work)
  }

  list(projectId: string): TaskCard[] {
    const rows = this.db.prepare(`${selectCards} WHERE card.project_id = ? ORDER BY number`)
      .all(projectId) as unknown as CardRow[]
    return rows.map(cardWithResult)
  }

  get(input: TaskRef): TaskCard {
    const row = this.db.prepare(`${selectCards} WHERE card.project_id = ? AND card.id = ?`)
      .get(input.projectId, input.taskId) as unknown as CardRow | undefined
    if (!row) throw new UserError('任务卡不存在。')
    if (row.revision !== input.revision) throw new UserError('任务卡已更新，请查看当前版本。')
    return cardWithResult(row)
  }

  saveDraft(input: TaskDraft, holdReason: string | null): string {
    const taskId = input.previous?.taskId ?? randomUUID()
    const revision = (input.previous?.revision ?? 0) + 1
    const status = holdReason ? 'held' : 'pending'

    if (input.previous) {
      this.db.prepare('UPDATE task_cards SET revision = ?, status = ?, hold_reason = ? WHERE id = ?')
        .run(revision, status, holdReason, taskId)
    } else {
      this.db.prepare(`
        INSERT INTO task_cards (id, project_id, number, source_chat_id, revision, status, hold_reason)
        SELECT ?, ?, COALESCE(MAX(number), 0) + 1, ?, ?, ?, ? FROM task_cards WHERE project_id = ?
      `).run(taskId, input.projectId, input.sourceChatId, revision, status, holdReason, input.projectId)
    }
    this.db.prepare(`
      INSERT INTO task_revisions (task_id, revision, project_id, target_chat_id, title, instructions, acceptance)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `).run(taskId, revision, input.projectId, input.targetChatId, input.title, input.instructions, input.acceptance)
    return taskId
  }

  holdPending(projectId: string, reason: string): void {
    this.db.prepare("UPDATE task_cards SET status = 'held', hold_reason = ? WHERE project_id = ? AND status = 'pending'")
      .run(reason, projectId)
  }

  hold(taskId: string, reason: string): void {
    this.db.prepare("UPDATE task_cards SET status = 'held', hold_reason = ? WHERE id = ?").run(reason, taskId)
  }

  cancel(taskId: string): void {
    this.db.prepare("UPDATE task_cards SET status = 'cancelled', hold_reason = NULL WHERE id = ?").run(taskId)
  }

  activeChat(projectId: string): string | undefined {
    return this.db.prepare(`
      SELECT target_chat_id FROM project_leases AS lease
      JOIN dispatch_attempts AS attempt ON attempt.id = lease.attempt_id
      JOIN task_revisions AS revision ON revision.task_id = attempt.task_id AND revision.revision = attempt.revision
      WHERE lease.project_id = ?
    `).get(projectId)?.target_chat_id as string | undefined
  }

  hasConfirmation(input: DispatchConfirmation): boolean {
    const original = this.db.prepare(`
      SELECT task_id AS taskId, revision FROM dispatch_confirmations WHERE project_id = ? AND action_id = ?
    `).get(input.projectId, input.actionId)
    if (!original) return false
    if (original.taskId !== input.taskId || original.revision !== input.revision) {
      throw new UserError('该确认操作已绑定其他任务卡或版本。')
    }
    return true
  }

  rememberConfirmation(input: DispatchConfirmation, attemptId: string | null): void {
    this.db.prepare(`
      INSERT INTO dispatch_confirmations (project_id, action_id, task_id, revision, attempt_id)
      VALUES (?, ?, ?, ?, ?)
    `).run(input.projectId, input.actionId, input.taskId, input.revision, attemptId)
  }

  existingAttempt(input: TaskRef): string | undefined {
    const row = this.db.prepare(`
      SELECT id FROM dispatch_attempts WHERE project_id = ? AND task_id = ? AND revision = ?
    `).get(input.projectId, input.taskId, input.revision)
    return row?.id as string | undefined
  }

  activeDispatches(): ActiveDispatch[] {
    return this.db.prepare(`
      SELECT attempt.id, attempt.started_at AS startedAt, revision.title, roles.name AS roleName
      FROM project_leases AS lease
      JOIN dispatch_attempts AS attempt ON attempt.id = lease.attempt_id
      JOIN task_revisions AS revision ON revision.task_id = attempt.task_id AND revision.revision = attempt.revision
      JOIN chats ON chats.id = revision.target_chat_id
      JOIN roles ON roles.id = chats.role_id
    `).all() as unknown as ActiveDispatch[]
  }

  start(input: TaskRef, confirmedHead: string | null, startedAt: string): string {
    const attemptId = randomUUID()
    this.db.prepare(`
      INSERT INTO dispatch_attempts (id, project_id, task_id, revision, confirmed_head, started_at)
      VALUES (?, ?, ?, ?, ?, ?)
    `).run(attemptId, input.projectId, input.taskId, input.revision, confirmedHead, startedAt)
    this.db.prepare('INSERT INTO project_leases (project_id, attempt_id) VALUES (?, ?)').run(input.projectId, attemptId)
    this.db.prepare("UPDATE task_cards SET status = 'running', hold_reason = NULL WHERE id = ?").run(input.taskId)
    return attemptId
  }

  finish(attemptId: string, result: Pick<TaskResult, 'summary' | 'note'>): string | undefined {
    return this.transaction(() => {
      const lease = this.db.prepare(`
        SELECT lease.project_id AS projectId, attempt.task_id AS taskId
        FROM project_leases AS lease JOIN dispatch_attempts AS attempt ON attempt.id = lease.attempt_id
        WHERE lease.attempt_id = ?
      `).get(attemptId) as { projectId: string; taskId: string } | undefined
      if (!lease) return undefined

      this.db.prepare('INSERT INTO task_results (id, attempt_id, summary, note, recorded_at) VALUES (?, ?, ?, ?, ?)')
        .run(randomUUID(), attemptId, result.summary, result.note, new Date().toISOString())
      this.db.prepare("UPDATE task_cards SET status = 'returned' WHERE id = ?").run(lease.taskId)
      this.db.prepare('DELETE FROM project_leases WHERE attempt_id = ?').run(attemptId)
      return lease.projectId
    })
  }
}
