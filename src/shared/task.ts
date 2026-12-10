export type OccupiedState = 'busy' | 'waiting' | 'unknown'

export type ProjectActivity =
  | { state: 'idle' }
  | { state: OccupiedState; chatId: string; source: 'simulation' | 'dispatch' }

export interface SimulationInput {
  projectId: string
  state: 'idle' | OccupiedState
  chatId?: string
}

export type TaskStatus = 'pending' | 'held' | 'running' | 'returned' | 'cancelled'

export interface TaskResult {
  id: string
  summary: string
  note: string
  confirmedHead: string | null
}

export interface TaskCard {
  id: string
  number: number
  revision: number
  sourceChatId: string
  targetChatId: string
  title: string
  instructions: string
  acceptance: string
  status: TaskStatus
  holdReason: string | null
  result: TaskResult | null
}

export interface TaskRef {
  projectId: string
  taskId: string
  revision: number
}

export interface DispatchConfirmation extends TaskRef {
  actionId: string
}

export interface TaskDraft {
  projectId: string
  sourceChatId: string
  targetChatId: string
  title: string
  instructions: string
  acceptance: string
  previous?: Omit<TaskRef, 'projectId'>
}

export function taskNumber(number: number): string {
  return `DR-${String(number).padStart(3, '0')}`
}

export function activityReason(activity: ProjectActivity, roleName?: string): string {
  if (activity.state === 'idle') return ''
  const subject = roleName ?? '绑定聊天'
  switch (activity.state) {
    case 'busy': return `${subject}正在执行`
    case 'waiting': return `${subject}正在等待输入`
    case 'unknown': return `${subject}的状态待确认`
  }
}
