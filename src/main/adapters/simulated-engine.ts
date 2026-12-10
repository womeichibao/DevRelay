import type { ProjectActivity, TaskCard, TaskResult } from '../../shared/task'

export class SimulatedEngine {
  private readonly activities = new Map<string, ProjectActivity>()
  private readonly timers = new Set<ReturnType<typeof setTimeout>>()

  activity(projectId: string): ProjectActivity {
    return this.activities.get(projectId) ?? { state: 'idle' }
  }

  setActivity(projectId: string, activity: ProjectActivity): void {
    if (activity.state === 'idle') this.activities.delete(projectId)
    else this.activities.set(projectId, activity)
  }

  start(task: TaskCard, roleName: string, complete: (result: Pick<TaskResult, 'summary' | 'note'>) => void): void {
    const timer = setTimeout(() => {
      this.timers.delete(timer)
      complete({
        summary: `${roleName}已完成「${task.title}」的模拟执行。`,
        note: '模拟引擎已回传任务结果，验收条件仍待实际验证。',
      })
    }, 2400)
    this.timers.add(timer)
  }

  stop(): void {
    for (const timer of this.timers) clearTimeout(timer)
    this.timers.clear()
  }
}
