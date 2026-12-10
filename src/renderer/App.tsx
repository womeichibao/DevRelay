import { createResource, createSignal, For, Show } from 'solid-js'
import { Avatar } from './Avatar'

const api = window.devRelay

function errorText(error: unknown) {
  return error instanceof Error ? error.message : '操作失败，请重试。'
}

export function App() {
  const [projectId, setProjectId] = createSignal('')
  const [chatId, setChatId] = createSignal('')
  const [detailsOpen, setDetailsOpen] = createSignal(true)
  const [roleSettings, setRoleSettings] = createSignal(false)
  const [notice, setNotice] = createSignal('')
  const [addingProject, setAddingProject] = createSignal(false)
  const [savingRole, setSavingRole] = createSignal(false)
  const [roleError, setRoleError] = createSignal('')
  let roleDialog!: HTMLDialogElement

  const [projects, { mutate: setProjects }] = createResource(async () => {
    const list = await api.listProjects()
    const last = localStorage.getItem('selected-project')
    const initial = list.find((item) => item.id === last) ?? list[0]
    if (initial) selectProject(initial.id)
    return list
  })
  const [snapshot, { refetch }] = createResource(projectId, (id) => api.getProject(id))
  const projectList = () => projects.error ? [] : projects() ?? []
  const project = () => projectList().find((item) => item.id === projectId())
  const current = () => {
    const value = snapshot.error ? undefined : snapshot()
    return value?.project.id === projectId() ? value : undefined
  }
  const roles = () => current()?.roles ?? []
  const role = () => roles().find((item) => item.chatId === chatId()) ?? roles()[0]

  function selectProject(id: string) {
    setProjectId(id)
    setChatId('')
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
            {(active) => <article class="message">
              <Avatar kind={active().kind} name={active().name} size="large" />
              <div class="message-content">
                <div class="message-author">{active().name}</div>
                <p class="bubble">{active().description}。</p>
              </div>
            </article>}
          </Show>
        </div>
        <Show when={role()}>
          <div class="composer"><input aria-label="消息" placeholder="输入消息…" disabled /></div>
        </Show>
      </main>

      <Show when={detailsOpen()}>
        <aside class="detail-pane" aria-label="任务详情栏">
          <div class="detail-scroll">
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
              </>}
            </Show>
          </div>
        </aside>
      </Show>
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
