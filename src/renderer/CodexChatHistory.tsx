import { createEffect, createResource, createSignal, For, Match, onCleanup, Show, Switch } from 'solid-js'
import type { CodexHistoryMessage, CodexMessagePage } from '../shared/bridge'
import type { Role } from '../shared/project'
import { Avatar } from './Avatar'
import { errorText } from './task-dialogs'

function mergeMessages(earlier: CodexHistoryMessage[], later: CodexHistoryMessage[]) {
  const byId = new Map([...earlier, ...later].map((message) => [message.id, message]))
  return [...byId.values()]
}

export function CodexChatHistory(props: { projectId: string; role: Role }) {
  const api = window.devRelay
  const watchId = crypto.randomUUID()
  const projectId = props.projectId
  const chatId = props.role.chatId
  const [watchFailed, setWatchFailed] = createSignal(false)
  const [history, setHistory] = createSignal<CodexMessagePage>()
  const [loadingEarlier, setLoadingEarlier] = createSignal(false)
  const [earlierError, setEarlierError] = createSignal('')
  const watching = api.watchCodexHistory(projectId, chatId, watchId).catch(() => setWatchFailed(true))
  const [latest, { refetch }] = createResource(async () => {
    await watching
    return api.readCodexHistory(projectId, chatId)
  })
  const unsubscribe = api.onCodexHistoryChanged((id) => { if (id === watchId) void refetch() })
  onCleanup(() => {
    unsubscribe()
    void api.stopWatchingCodexHistory(watchId).catch(() => {})
  })

  createEffect(() => {
    if (latest.loading || latest.error) return
    const page = latest()
    if (!page) return
    setHistory((current) => ({
      messages: mergeMessages(current?.messages ?? [], page.messages),
      nextCursor: current ? current.nextCursor : page.nextCursor,
    }))
  })

  async function loadEarlier() {
    const cursor = history()?.nextCursor
    if (!cursor || loadingEarlier()) return
    setEarlierError('')
    setLoadingEarlier(true)
    try {
      const page = await api.readCodexHistory(projectId, chatId, cursor)
      setHistory((current) => ({
        messages: mergeMessages(page.messages, current?.messages ?? []),
        nextCursor: page.nextCursor,
      }))
    } catch (error) {
      setEarlierError(errorText(error))
    } finally {
      setLoadingEarlier(false)
    }
  }

  return (
    <Switch>
      <Match when={!history() && latest.loading}><p class="history-status" role="status">正在读取 Codex 会话历史…</p></Match>
      <Match when={!history() && latest.error}><p class="form-error" role="alert">{errorText(latest.error)}</p></Match>
      <Match when={history()}>{(loaded) => <>
        <Show when={watchFailed()}><p class="history-status" role="status">当前会话暂时无法自动刷新。</p></Show>
        <Show when={latest.error}><p class="form-error" role="alert">{errorText(latest.error)}</p></Show>
        <Show when={loaded().nextCursor}>
          <div class="history-pagination">
            <button type="button" class="button" disabled={loadingEarlier()} onClick={() => void loadEarlier()}>
              {loadingEarlier() ? '正在加载…' : '加载更早消息'}
            </button>
            <Show when={earlierError()}><p class="form-error" role="alert">{earlierError()}</p></Show>
          </div>
        </Show>
        <For each={loaded().messages} fallback={<p class="history-status">暂无文本消息。</p>}>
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
