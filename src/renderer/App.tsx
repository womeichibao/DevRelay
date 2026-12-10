import { createSignal, For, Show } from 'solid-js'
import { builtInRoles } from '../shared/roles'
import { Avatar } from './Avatar'

export function App() {
  const [roleIndex, setRoleIndex] = createSignal(0)
  const [detailsOpen, setDetailsOpen] = createSignal(true)
  const role = () => builtInRoles[roleIndex()]

  return (
    <div class="workbench" classList={{ 'detail-closed': !detailsOpen() }}>
      <header class="titlebar">
        <div class="brand"><span class="brand-mark" aria-hidden="true">»</span>DevRelay</div>
        <div class="chat-title">
          <Avatar kind={role().kind} name={role().name} size="small" />
          <h1>{role().name}</h1>
        </div>
        <div class="title-actions">
          <button class="quiet" type="button" onClick={() => setDetailsOpen(!detailsOpen())} aria-expanded={detailsOpen()}>
            {detailsOpen() ? '收起详情' : '任务详情'}
          </button>
        </div>
      </header>

      <aside class="project-pane" aria-label="项目栏">
        <div class="pane-label">项目</div>
        <h2 class="project-name">DevRelay</h2>
        <nav aria-label="角色聊天" class="role-list">
          <For each={builtInRoles}>{(item, index) =>
            <button class="role-row" aria-pressed={roleIndex() === index()} onClick={() => setRoleIndex(index())}>
              <Avatar kind={item.kind} name={item.name} />
              <span>{item.name}</span>
            </button>
          }</For>
        </nav>
      </aside>

      <main class="chat-pane" aria-label="聊天区">
        <div class="chat-scroll">
          <article class="message">
            <Avatar kind={role().kind} name={role().name} size="large" />
            <div class="message-content">
              <div class="message-author">{role().name}</div>
              <p class="bubble">{role().description}。</p>
            </div>
          </article>
        </div>
        <div class="composer"><input aria-label="消息" placeholder="输入消息…" disabled /></div>
      </main>

      <Show when={detailsOpen()}>
        <aside class="detail-pane" aria-label="任务详情栏">
          <div class="detail-scroll">
            <h2>任务详情</h2>
            <p class="empty-detail">选中聊天中的任务卡查看详情。</p>
          </div>
        </aside>
      </Show>
    </div>
  )
}
