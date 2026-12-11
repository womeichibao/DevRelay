import { createResource, createSignal, For, onCleanup, Show } from 'solid-js'
import { activityReason, type TaskCard } from '../shared/task'
import { Avatar } from './Avatar'
import { CodexBindingForm } from './CodexBindingForm'
import { CodexChatHistory } from './CodexChatHistory'
import { DraftDialog, errorText, SimulationDialog } from './task-dialogs'
import { TaskDetails, TaskMessage } from './tasks'

const api = window.devRelay

const projectStates = {
  idle: '项目空闲',
  busy: '项目忙碌',
  waiting: '等待输入',
  unknown: '状态待确认',
} as const

export function App() {
  const [projectId, setProjectId] = createSignal('')
  const [chatId, setChatId] = createSignal('')
  const [detailsOpen, setDetailsOpen] = createSignal(true)
  const [roleSettings, setRoleSettings] = createSignal(false)
  const [notice, setNotice] = createSignal('')
  const [addingProject, setAddingProject] = createSignal(false)
  const [savingRole, setSavingRole] = createSignal(false)
  const [roleError, setRoleError] = createSignal('')
  const [taskId, setTaskId] = createSignal('')
  const [taskError, setTaskError] = createSignal('')
  const [taskPending, setTaskPending] = createSignal(false)
  const [draft, setDraft] = createSignal<{ card: TaskCard | null }>()
  const [simulationOpen, setSimulationOpen] = createSignal(false)
  let roleDialog!: HTMLDialogElement

  const [projects, { mutate: setProjects }] = createResource(async () => {
    const list = await api.listProjects()
    const last = localStorage.getItem('selected-project')
    const initial = list.find((item) => item.id === last) ?? list[0]
    if (initial) selectProject(initial.id)
    return list
  })
  const [snapshot, { refetch }] = createResource(projectId, (id) => api.getProject(id))
  onCleanup(api.onProjectChanged((id) => {
    if (id === projectId()) void refetch()
  }))
  const projectList = () => projects.error ? [] : projects() ?? []
  const project = () => projectList().find((item) => item.id === projectId())
  const current = () => {
    const value = snapshot.error ? undefined : snapshot()
    return value?.project.id === projectId() ? value : undefined
  }
  const roles = () => current()?.roles ?? []
  const findRole = (id: string) => roles().find((item) => item.chatId === id)
  const role = () => findRole(chatId()) ?? roles()[0]
  const historyKey = () => {
    const active = role()
    return active?.codexThreadId && active.codexStorageNamespace
      ? JSON.stringify([active.chatId, active.codexStorageNamespace, active.codexThreadId]) : false
  }
  const business = () => roles().find((item) => item.kind === 'business')
  const selected = () => current()?.tasks.find((card) => card.id === taskId())
  const activity = () => current()?.activity
  const blocked = () => {
    const active = activity()
    return active && active.state !== 'idle' ? activityReason(active, findRole(active.chatId)?.name) : ''
  }
  const heldCount = () => current()?.tasks.filter((card) => card.status === 'held').length ?? 0
  const chatCards = () => {
    const active = role()
    return current()?.tasks.filter((card) => active?.chatId === card.sourceChatId
      || (active?.chatId === card.targetChatId && (card.status === 'running' || card.status === 'returned'))) ?? []
  }

  function selectTask(id: string) {
    setTaskId(id)
    setTaskError('')
    setRoleSettings(false)
    setDetailsOpen(true)
  }

  async function runTaskCommand(action: 'holdTask' | 'cancelTask' | 'confirmDispatch') {
    const card = selected()
    if (!card || taskPending()) return
    const id = projectId()
    setTaskPending(true)
    setTaskError('')
    try {
      const reference = { projectId: id, taskId: card.id, revision: card.revision }
      if (action === 'confirmDispatch') {
        await api.confirmDispatch({ ...reference, actionId: crypto.randomUUID() })
      } else {
        await api[action](reference)
      }
    } catch (error) {
      if (id === projectId() && card.id === taskId()) setTaskError(errorText(error))
    } finally {
      setTaskPending(false)
    }
  }

  function selectProject(id: string) {
    setProjectId(id)
    setChatId('')
    setTaskId('')
    setTaskError('')
    setRoleSettings(false)
    setNotice('')
    localStorage.setItem('selected-project', id)
  }

  async function addProject() {
    setAddingProject(true)
    setNotice('')
    try {
      const added = await api.addProject()
      if (added) {
        setProjects((old) => old?.some((item) => item.id === added.id) ? old : [...old ?? [], added])
        selectProject(added.id)
      }
    } catch (error) {
      setNotice(errorText(error))
    } finally {
      setAddingProject(false)
    }
  }

  async function saveRole(event: SubmitEvent & { currentTarget: HTMLFormElement }) {
    event.preventDefault()
    const form = event.currentTarget
    const data = new FormData(form)
    const id = projectId()
    setSavingRole(true)
    setRoleError('')
    try {
      await api.addRole({ projectId: id, name: String(data.get('name')), description: String(data.get('description')) })
      const updated = await refetch()
      if (projectId() === id) {
        const newRole = updated?.roles.find((item) => item.name === String(data.get('name')).normalize('NFC').trim())
        if (newRole) setChatId(newRole.chatId)
        setRoleSettings(true)
        setDetailsOpen(true)
      }
      roleDialog.close()
      form.reset()
    } catch (error) {
      setRoleError(errorText(error))
    } finally {
      setSavingRole(false)
    }
  }

  return (
    <div class="workbench" classList={{ 'detail-closed': !detailsOpen() }}>
      <header class="titlebar">
        <div class="brand"><span class="brand-mark" aria-hidden="true">»</span>DevRelay</div>
        <div class="chat-title">
          <Show when={role()} fallback={<h1>项目工作台</h1>}>
            {(active) => <>
              <Avatar kind={active().kind} name={active().name} size="small" />
              <h1>{active().name}</h1>
            </>}
          </Show>
          <Show when={activity()}>{(active) =>
            <button class="project-status" classList={{ occupied: active().state !== 'idle' }}
              type="button" aria-label="模拟占用" title={blocked() || '模拟项目占用'}
              onClick={() => setSimulationOpen(true)}>
              <i aria-hidden="true" />{projectStates[active().state]}<span aria-hidden="true">⌄</span>
            </button>
          }</Show>
        </div>
        <div class="title-actions">
          <Show when={current()?.version}>
            {(version) => <span class="branch" title={version().head ?? '尚无提交'}>
              <span aria-hidden="true">⎇</span> {version().branch ?? version().head?.slice(0, 7) ?? '无分支'}
            </span>}
          </Show>
          <button class="quiet" type="button" onClick={() => setDetailsOpen(!detailsOpen())} aria-expanded={detailsOpen()}>
            {detailsOpen() ? '收起详情' : '打开详情'}
          </button>
        </div>
      </header>

      <aside class="project-pane" aria-label="项目栏">
        <div class="project-toolbar">
          <label class="pane-label" for="project-picker">项目</label>
          <button class="quiet" onClick={addProject} disabled={addingProject() || projects.loading}>＋ 添加项目</button>
        </div>
        <Show when={project()}>
          <select id="project-picker" class="project-picker" value={projectId()}
            onChange={(event) => selectProject(event.currentTarget.value)} title={project()?.directory}>
            <For each={projectList()}>{(item) => <option value={item.id}>{item.name}</option>}</For>
          </select>
          <nav aria-label="角色聊天" class="role-list">
            <For each={roles()}>{(item) =>
              <button class="role-row" aria-pressed={role()?.chatId === item.chatId} onClick={() => {
                setChatId(item.chatId)
                setRoleSettings(false)
              }}>
                <Avatar kind={item.kind} name={item.name} />
                <span>{item.name}</span>
              </button>
            }</For>
          </nav>
          <button class="quiet add-role" disabled={!current()} onClick={() => {
            setRoleError('')
            roleDialog.showModal()
          }}>＋ 新增角色</button>
        </Show>
        <Show when={notice()}><p class="sidebar-error" role="alert">{notice()}</p></Show>
      </aside>

      <main class="chat-pane" aria-label="聊天区">
        <Show when={activity()?.state === 'idle' && heldCount() > 0}>
          <div class="ready-notice" role="status">
            <p>项目已空闲。{heldCount()} 张卡片仍挂起，请选卡确认发送。</p>
            <Show when={role()?.kind !== 'business'}>
              <button class="quiet" onClick={() => {
                setChatId(business()?.chatId ?? '')
                setRoleSettings(false)
              }}>查看主业务</button>
            </Show>
          </div>
        </Show>
        <div class="chat-scroll">
          <Show when={role()} fallback={<div class="empty-chat">
            <h2>{project() ? '正在读取项目' : '开始使用 DevRelay'}</h2>
            <p>{project() ? '正在加载项目角色和工作目录。' : '添加一个本地 Git 项目，开始使用角色聊天。'}</p>
            <Show when={projects.error || snapshot.error}>
              <p role="alert">{errorText(projects.error || snapshot.error)}</p>
            </Show>
            <Show when={!project()}><button class="button primary" onClick={addProject}
              disabled={addingProject() || projects.loading}>添加项目</button></Show>
          </div>}>
            {(active) => <>
              <Show when={historyKey()} keyed fallback={<article class="message">
                <Avatar kind={active().kind} name={active().name} size="large" />
                <div class="message-content">
                  <div class="message-author">{active().name}</div>
                  <p class="bubble">{active().description}。</p>
                </div>
              </article>}>
                {(_key) => <CodexChatHistory projectId={projectId()} role={active()} />}
              </Show>
              <For each={chatCards()}>{(card) => <TaskMessage card={card} author={active()}
                target={active().kind === 'business' ? findRole(card.targetChatId) : undefined}
                selected={taskId() === card.id && detailsOpen() && !roleSettings()}
                showResult={active().kind === 'business'}
                showRunning={active().chatId === card.targetChatId}
                select={() => selectTask(card.id)} />}
              </For>
            </>}
          </Show>
        </div>
        <Show when={role()?.kind === 'business'}>
          <div class="composer task-composer">
            <button class="quiet" onClick={() => setDraft({ card: null })}>＋ 新建任务卡</button>
          </div>
        </Show>
      </main>

      <Show when={detailsOpen()}>
        <aside class="detail-pane" aria-label="任务详情栏">
          <Show when={!roleSettings() && selected()} fallback={<div class="detail-scroll">
            <Show when={roleSettings() && role()} fallback={<>
              <h2>任务详情</h2>
              <p class="empty-detail">选中聊天中的任务卡查看详情。</p>
              <Show when={role()}><button class="quiet role-settings" onClick={() => setRoleSettings(true)}>角色设置</button></Show>
            </>}>
              {(active) => <>
                <div class="detail-heading">
                  <h2>角色设置</h2>
                  <button class="quiet" onClick={() => setRoleSettings(false)}>任务详情</button>
                </div>
                <div class="role-profile">
                  <Avatar kind={active().kind} name={active().name} size="large" />
                  <div><strong>{active().name}</strong><p>{active().description}</p></div>
                </div>
                <dl class="metadata">
                  <dt>工作目录</dt><dd>{project()?.directory}</dd>
                  <dt>聊天引擎</dt><dd>模拟引擎</dd>
                  <Show when={active().readOnly}><dt>工作区权限</dt><dd><span class="access-label">只读</span></dd></Show>
                </dl>
                <CodexBindingForm projectId={projectId()} role={active()}
                  refresh={async () => { await refetch() }} />
              </>}
            </Show>
          </div>}>
            {(card) => <TaskDetails card={card()} directory={project()?.directory ?? ''}
              source={findRole(card().sourceChatId)} target={findRole(card().targetChatId)}
              blocked={blocked()} pending={taskPending()} error={taskError()}
              edit={() => setDraft({ card: card() })} hold={() => void runTaskCommand('holdTask')}
              cancel={() => void runTaskCommand('cancelTask')} confirm={() => void runTaskCommand('confirmDispatch')}
              openRole={() => setRoleSettings(true)} />}
          </Show>
        </aside>
      </Show>
      <Show when={draft()} keyed>{(edit) =>
        <DraftDialog projectId={projectId()} sourceChatId={business()?.chatId ?? ''} roles={roles()} task={edit.card}
          close={() => setDraft(undefined)} saved={(id) => {
            setDraft(undefined)
            selectTask(id)
          }} />
      }</Show>
      <Show when={simulationOpen() && current()}>{(model) =>
        <SimulationDialog projectId={model().project.id} simulation={model().simulation}
          roles={roles()} close={() => setSimulationOpen(false)} />
      }</Show>
      <dialog ref={roleDialog} class="sheet" aria-labelledby="role-dialog-title"
        onCancel={(event) => { if (savingRole()) event.preventDefault() }}>
        <form onSubmit={saveRole}>
          <h2 id="role-dialog-title">新增角色</h2>
          <label>角色名称<input name="name" required maxLength={40} placeholder="例：文档核对" /></label>
          <label>职责描述<textarea name="description" required maxLength={500} rows={3}
            placeholder="描述这个角色可以接收的任务" /></label>
          <dl class="metadata sheet-meta">
            <dt>聊天引擎</dt><dd>模拟引擎</dd>
            <dt>工作区权限</dt><dd><span class="access-label">只读</span></dd>
          </dl>
          <Show when={roleError()}><p class="form-error" role="alert">{roleError()}</p></Show>
          <div class="sheet-actions">
            <button type="button" class="button" disabled={savingRole()} onClick={() => roleDialog.close()}>取消</button>
            <button type="submit" class="button primary" disabled={savingRole()}>保存角色</button>
          </div>
        </form>
      </dialog>
    </div>
  )
}
