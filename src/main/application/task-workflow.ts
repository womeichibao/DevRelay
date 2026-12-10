import {
  activityReason, type DispatchConfirmation, type ProjectActivity, type SimulationInput, type TaskCard, type TaskDraft, type TaskRef,
} from '../../shared/task'
import type { SimulatedEngine } from '../adapters/simulated-engine'
import type { Projects } from '../storage/projects'
import type { Tasks } from '../storage/tasks'
import { readVersion } from '../workspace/git'
import { UserError } from './input'

function ensureEditable(card: TaskCard): void {
  if (card.status !== 'pending' && card.status !== 'held') {
    throw new UserError('只可操作待确认或已挂起的任务卡。')
  }
}

export interface ActiveDispatch {
  id: string
  startedAt: string
  title: string
  roleName: string
}

export class TaskWorkflow {
  constructor(
    private readonly projects: Projects,
    private readonly tasks: Tasks,
    private readonly engine: SimulatedEngine,
    private readonly changed: (projectId: string) => void,
  ) {}

  activity(projectId: string): ProjectActivity {
    const chatId = this.tasks.activeChat(projectId)
    if (chatId) return { state: 'busy', chatId, source: 'dispatch' }
    return this.engine.activity(projectId)
  }

  snapshot(projectId: string) {
    return {
      activity: this.activity(projectId),
      simulation: this.engine.activity(projectId),
      tasks: this.tasks.list(projectId),
    }
  }

  setSimulation(input: SimulationInput): void {
    this.projects.get(input.projectId)
    if (input.state === 'idle') {
      this.engine.setActivity(input.projectId, { state: 'idle' })
    } else {
      const role = this.projects.roles(input.projectId).find((item) => item.chatId === input.chatId)
      if (!role) throw new UserError('请选择该项目的占用聊天。')
      const activity = { state: input.state, chatId: role.chatId, source: 'simulation' } as const
      this.tasks.holdPending(input.projectId, activityReason(activity, role.name))
      this.engine.setActivity(input.projectId, activity)
    }
    this.changed(input.projectId)
  }

  saveDraft(input: TaskDraft): string {
    const taskId = this.tasks.transaction(() => {
      const roles = this.projects.roles(input.projectId)
      const source = roles.find((item) => item.chatId === input.sourceChatId && item.kind === 'business')
      if (!source) throw new UserError('请在该项目的主业务聊天创建任务。')
      const target = roles.find((item) => item.chatId === input.targetChatId && item.kind !== 'business')
      if (!target) throw new UserError('请选择该项目的接收角色。')

      const previous = input.previous && this.tasks.get({ ...input.previous, projectId: input.projectId })
      if (previous) {
        ensureEditable(previous)
        if (previous.sourceChatId !== source.chatId) throw new UserError('任务卡不属于当前聊天。')
      }

      const activity = this.activity(input.projectId)
      const occupiedBy = activity.state === 'idle' ? undefined : roles.find((role) => role.chatId === activity.chatId)
      const reason = activityReason(activity, occupiedBy?.name) || previous?.holdReason || null
      return this.tasks.saveDraft(input, reason)
    })
    this.changed(input.projectId)
    return taskId
  }

  hold(input: TaskRef): void {
    this.tasks.transaction(() => {
      ensureEditable(this.tasks.get(input))
      this.tasks.hold(input.taskId, this.currentHoldReason(input.projectId) || '由你挂起')
    })
    this.changed(input.projectId)
  }

  cancel(input: TaskRef): void {
    this.tasks.transaction(() => {
      ensureEditable(this.tasks.get(input))
      this.tasks.cancel(input.taskId)
    })
    this.changed(input.projectId)
  }

  async confirm(input: DispatchConfirmation): Promise<void> {
    const project = this.projects.get(input.projectId)
    const version = await readVersion(project.directory)
    const dispatch = this.tasks.transaction(() => {
      if (this.tasks.hasConfirmation(input)) return undefined
      const task = this.tasks.get(input)
      const existingAttempt = this.tasks.existingAttempt(input)
      if (existingAttempt) {
        this.tasks.rememberConfirmation(input, existingAttempt)
        return undefined
      }

      ensureEditable(task)
      const role = this.projects.roles(input.projectId).find((item) => item.chatId === task.targetChatId)
      if (!role) throw new UserError('接收角色已变更，请重新选择。')

      const reason = this.currentHoldReason(input.projectId) || (version ? '' : '无法读取项目 Git 状态')
      if (reason) {
        this.tasks.hold(input.taskId, reason)
        this.tasks.rememberConfirmation(input, null)
        return undefined
      }

      const startedAt = new Date().toISOString()
      const id = this.tasks.start(input, version?.head ?? null, startedAt)
      this.tasks.rememberConfirmation(input, id)
      this.tasks.holdPending(input.projectId, `${role.name}正在执行`)
      return { id, startedAt, title: task.title, roleName: role.name }
    })

    if (dispatch) this.schedule(dispatch)
    this.changed(input.projectId)
  }

  restoreActiveDispatches(): void {
    for (const dispatch of this.tasks.activeDispatches()) this.schedule(dispatch)
  }

  private schedule(dispatch: ActiveDispatch): void {
    this.engine.schedule(dispatch, (result) => {
      try {
        const projectId = this.tasks.finish(dispatch.id, result)
        if (projectId) this.changed(projectId)
      } catch (error) {
        console.error('模拟引擎回传失败', error)
      }
    })
  }

  private currentHoldReason(projectId: string): string {
    const activity = this.activity(projectId)
    if (activity.state === 'idle') return ''
    const role = this.projects.roles(projectId).find((item) => item.chatId === activity.chatId)
    return activityReason(activity, role?.name)
  }
}
