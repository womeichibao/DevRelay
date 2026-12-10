import { createSignal, For, onMount, Show } from 'solid-js'
import type { Role } from '../shared/project'
import type { ProjectActivity, SimulationInput, TaskCard, TaskDraft } from '../shared/task'

export function errorText(error: unknown): string {
  return error instanceof Error ? error.message : '操作失败，请重试。'
}

export function DraftDialog(props: {
  projectId: string
  sourceChatId: string
  roles: Role[]
  task: TaskCard | null
  saved: (taskId: string) => void
  close: () => void
}) {
  let dialog!: HTMLDialogElement
  const [saving, setSaving] = createSignal(false)
  const [error, setError] = createSignal('')
  onMount(() => dialog.showModal())

  async function save(event: SubmitEvent & { currentTarget: HTMLFormElement }) {
    event.preventDefault()
    const data = new FormData(event.currentTarget)
    const task = props.task
    const draft: TaskDraft = {
      projectId: props.projectId,
      sourceChatId: props.sourceChatId,
      targetChatId: String(data.get('target')),
      title: String(data.get('title')),
      instructions: String(data.get('instructions')),
      acceptance: String(data.get('acceptance')),
      previous: task ? { taskId: task.id, revision: task.revision } : undefined,
    }
    setSaving(true)
    setError('')
    try {
      props.saved(await window.devRelay.saveDraft(draft))
    } catch (cause) {
      setError(errorText(cause))
    } finally {
      setSaving(false)
    }
  }

  return (
    <dialog ref={dialog} class="sheet" aria-labelledby="draft-title" onClose={props.close}
      onCancel={(event) => { if (saving()) event.preventDefault() }}>
      <form onSubmit={save}>
        <h2 id="draft-title">{props.task ? '编辑任务卡' : '新建任务卡'}</h2>
        <label>任务标题<input name="title" value={props.task?.title ?? ''} required maxLength={90}
          placeholder="例：实现验收模板导入" /></label>
        <label>接收角色
          <select name="target">
            <For each={props.roles.filter((role) => role.kind !== 'business')}>{(role) =>
              <option value={role.chatId} selected={role.chatId === props.task?.targetChatId}>
                {role.name}{role.readOnly ? '（只读）' : ''}
              </option>
            }</For>
          </select>
        </label>
        <label>任务口令<textarea name="instructions" rows={3} required maxLength={4000}
          value={props.task?.instructions ?? ''} /></label>
        <label>验收条件<textarea name="acceptance" rows={3} required maxLength={2000}
          value={props.task?.acceptance ?? ''} placeholder="每行填写一项验收条件" /></label>
        <Show when={error()}><p class="form-error" role="alert">{error()}</p></Show>
        <div class="sheet-actions">
          <button type="button" class="button" disabled={saving()} onClick={() => dialog.close()}>取消</button>
          <button type="submit" class="button primary" disabled={saving()}>保存任务卡</button>
        </div>
      </form>
    </dialog>
  )
}

const simulationOptions = [
  { state: 'idle', label: '空闲' },
  { state: 'busy', label: '忙碌' },
  { state: 'waiting', label: '等待输入' },
  { state: 'unknown', label: '状态未知' },
] as const

export function SimulationDialog(props: {
  projectId: string
  simulation: ProjectActivity
  roles: Role[]
  close: () => void
}) {
  let dialog!: HTMLDialogElement
  const [state, setState] = createSignal<SimulationInput['state']>(props.simulation.state)
  const [saving, setSaving] = createSignal(false)
  const [error, setError] = createSignal('')
  const initialChat = props.simulation.state === 'idle'
    ? props.roles.find((role) => role.kind === 'tester')?.chatId
    : props.simulation.chatId

  onMount(() => dialog.showModal())

  async function save(event: SubmitEvent & { currentTarget: HTMLFormElement }) {
    event.preventDefault()
    const chatId = new FormData(event.currentTarget).get('chat')
    setSaving(true)
    setError('')
    try {
      await window.devRelay.setSimulation({ projectId: props.projectId, state: state(), chatId: String(chatId ?? '') })
      dialog.close()
    } catch (cause) {
      setError(errorText(cause))
    } finally {
      setSaving(false)
    }
  }

  return (
    <dialog ref={dialog} class="sheet" aria-labelledby="simulation-title" onClose={props.close}
      onCancel={(event) => { if (saving()) event.preventDefault() }}>
      <form onSubmit={save}>
        <h2 id="simulation-title">模拟项目占用</h2>
        <label>模拟状态
          <select onChange={(event) => setState(event.currentTarget.value as SimulationInput['state'])}>
            <For each={simulationOptions}>{(option) =>
              <option value={option.state} selected={option.state === state()}>{option.label}</option>
            }</For>
          </select>
        </label>
        <label>占用聊天
          <select name="chat" disabled={state() === 'idle'}>
            <For each={props.roles}>{(role) =>
              <option value={role.chatId} selected={role.chatId === initialChat}>{role.name}</option>
            }</For>
          </select>
        </label>
        <Show when={error()}><p class="form-error" role="alert">{error()}</p></Show>
        <div class="sheet-actions">
          <button type="button" class="button" disabled={saving()} onClick={() => dialog.close()}>取消</button>
          <button type="submit" class="button primary" disabled={saving()}>应用状态</button>
        </div>
      </form>
    </dialog>
  )
}
