import { createResource, createSignal, For, Match, onCleanup, Show, Switch } from 'solid-js'
import type { Role } from '../shared/project'
import { Avatar } from './Avatar'
import { errorText } from './task-dialogs'

export function CodexChatHistory(props: { projectId: string; role: Role }) {
  const api = window.devRelay
  const watchId = crypto.randomUUID()
  const projectId = props.projectId
  const chatId = props.role.chatId
  const [watchFailed, setWatchFailed] = createSignal(false)
  const watching = api.watchCodexHistory(projectId, chatId, watchId).catch(() => setWatchFailed(true))
  const [messages, { refetch }] = createResource(async () => {
    await watching
    return api.readCodexHistory(projectId, chatId)
  })
  const unsubscribe = api.onCodexHistoryChanged((id) => { if (id === watchId) void refetch() })
  onCleanup(() => {
    unsubscribe()
    void api.stopWatchingCodexHistory(watchId).catch(() => {})
  })

  return (
    <Switch>
      <Match when={messages.state === 'pending'}><p class="history-status" role="status">正在读取 Codex 会话历史…</p></Match>
      <Match when={messages.error}><p class="form-error" role="alert">{errorText(messages.error)}</p></Match>
      <Match when={messages()}>{(history) => <>
        <Show when={watchFailed()}><p class="history-status" role="status">当前会话暂时无法自动刷新。</p></Show>
        <For each={history()} fallback={<p class="history-status">这一页暂无文本消息。</p>}>
          {(message) => <article class="message" classList={{ 'history-user': message.author === 'user' }}>
            <Show when={message.author === 'assistant'}>
              <Avatar kind={props.role.kind} name={props.role.name} size="large" />
            </Show>
            <div class="message-content">
              <div class="message-author">{message.author === 'user' ? '你' : props.role.name}</div>
              <p class="bubble history-bubble">{message.text}</p>
            </div>
          </article>}
        </For>
      </>}</Match>
    </Switch>
  )
}
