import { createResource, For, Match, Show, Switch } from 'solid-js'
import type { Role } from '../shared/project'
import { Avatar } from './Avatar'
import { errorText } from './task-dialogs'

export function CodexChatHistory(props: { projectId: string; role: Role }) {
  const [messages] = createResource(() => window.devRelay.readCodexHistory(props.projectId, props.role.chatId))

  return (
    <Switch>
      <Match when={messages.loading}><p class="history-status" role="status">正在读取 Codex 会话历史…</p></Match>
      <Match when={messages.error}><p class="form-error" role="alert">{errorText(messages.error)}</p></Match>
      <Match when={messages()}>{(history) =>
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
      }</Match>
    </Switch>
  )
}
