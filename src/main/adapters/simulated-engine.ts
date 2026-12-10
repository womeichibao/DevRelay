import type { ProjectActivity, TaskResult } from '../../shared/task'
import type { ActiveDispatch } from '../application/task-workflow'

const durationMs = 2400

export class SimulatedEngine {
  private readonly activities = new Map<string, ProjectActivity>()
  private readonly timers = new Map<string, ReturnType<typeof setTimeout>>()

  activity(projectId: string): ProjectActivity {
    return this.activities.get(projectId) ?? { state: 'idle' }
  }

  setActivity(projectId: string, activity: ProjectActivity): void {
    if (activity.state === 'idle') this.activities.delete(projectId)
    else this.activities.set(projectId, activity)
  }

  schedule(dispatch: ActiveDispatch, complete: (result: Pick<TaskResult, 'summary' | 'note'>) => void): void {
    if (this.timers.has(dispatch.id)) return
    const elapsed = Math.max(0, Date.now() - Date.parse(dispatch.startedAt))
    const delay = Math.max(0, durationMs - elapsed)
    const timer = setTimeout(() => {
      this.timers.delete(dispatch.id)
      complete({
        summary: `${dispatch.roleName}已完成「${dispatch.title}」的模拟执行。`,
        note: '模拟引擎已回传任务结果，验收条件仍待实际验证。',
      })
    }, delay)
    this.timers.set(dispatch.id, timer)
  }

  stop(): void {
    for (const timer of this.timers.values()) clearTimeout(timer)
    this.timers.clear()
  }
}
