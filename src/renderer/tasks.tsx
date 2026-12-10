import { For, Show } from 'solid-js'
import type { Role } from '../shared/project'
import { taskNumber, type TaskCard, type TaskResult, type TaskStatus } from '../shared/task'
import { Avatar } from './Avatar'

const statusLabels: Record<TaskStatus, string> = {
  pending: '待确认',
  held: '已挂起',
  running: '执行中',
  returned: '已回传',
  cancelled: '已取消',
}

function Status(props: { status: TaskStatus }) {
  return <span class={`task-status ${props.status}`}><i aria-hidden="true" />{statusLabels[props.status]}</span>
}

function Result(props: { result: TaskResult; heading: string }) {
  return (
    <section class="task-result" data-result-id={props.result.id}>
      <h3>{props.heading}</h3>
      <p>{props.result.summary}</p>
      <p class="result-note">{props.result.note}</p>
      <Show when={props.result.confirmedHead}>{(head) =>
        <p class="result-version">派单时 HEAD <code title={head()}>{head().slice(0, 12)}</code></p>
      }</Show>
    </section>
  )
}

export function TaskMessage(props: {
  card: TaskCard
  author: Role
  target: Role | undefined
  selected: boolean
  showResult: boolean
  showRunning: boolean
  select: () => void
}) {
  return (
    <article class="message">
      <div classList={{ 'runner-avatar': props.showRunning && props.card.status === 'running' }}>
        <Avatar kind={props.author.kind} name={props.author.name} size="large" />
      </div>
      <div class="message-content">
        <div class="message-author">{props.author.name}</div>
        <button class="task-tile" aria-pressed={props.selected} onClick={props.select}>
          <span class="tile-top"><span class="task-number">{taskNumber(props.card.number)}</span><Status status={props.card.status} /></span>
          <strong>{props.card.title}</strong>
          <Show when={props.target}>{(target) => <span class="tile-route">交给 <Avatar kind={target().kind}
            name={target().name} size="small" />{target().name}</span>}</Show>
        </button>
        <Show when={props.showRunning && props.card.status === 'running'}>
          <div class="typing" role="status" aria-label="模拟执行中"><i /><i /><i /></div>
        </Show>
        <Show when={props.showResult && props.card.result}>
          {(result) => <Result result={result()} heading={`结果回传 · ${taskNumber(props.card.number)}`} />}
        </Show>
      </div>
    </article>
  )
}

export function TaskDetails(props: {
  card: TaskCard
  directory: string
  source: Role | undefined
  target: Role | undefined
  blocked: string
  pending: boolean
  error: string
  edit: () => void
  hold: () => void
  cancel: () => void
  confirm: () => void
  openRole: () => void
}) {
  const editable = () => props.card.status === 'pending' || props.card.status === 'held'
  return (
    <>
      <div class="detail-scroll">
        <div class="detail-heading">
          <h2>任务详情</h2>
          <button class="quiet" onClick={props.openRole}>角色设置</button>
        </div>
        <div class="detail-task-heading">
          <div class="tile-top"><span class="task-number">{taskNumber(props.card.number)}</span><Status status={props.card.status} /></div>
          <h3>{props.card.title}</h3>
        </div>
        <dl class="metadata">
          <dt>来源</dt><dd>{props.source?.name}</dd>
          <dt>接收角色</dt><dd class="metadata-role">
            <Show when={props.target}>{(target) => <>
              <Avatar kind={target().kind} name={target().name} size="small" />
              {target().name}
              <Show when={target().readOnly}><span class="access-label">只读</span></Show>
            </>}</Show>
          </dd>
          <dt>工作目录</dt><dd>{props.directory}</dd>
          <dt>卡片版本</dt><dd>v{props.card.revision}</dd>
        </dl>
        <section class="task-section">
          <h3>任务口令</h3>
          <p>{props.card.instructions}</p>
        </section>
        <section class="task-section">
          <h3>验收条件</h3>
          <ul class="criteria"><For each={props.card.acceptance.split('\n').map((line) => line.trim()).filter(Boolean)}>
            {(line) => <li>{line}</li>}
          </For></ul>
        </section>
        <Show when={editable() && props.blocked}>
          <p class="hold-notice">{props.blocked}，空闲后由你确认发送。</p>
        </Show>
        <Show when={props.card.status === 'held' && !props.blocked}>
          <p class="hold-notice">挂起原因 · {props.card.holdReason}。确认后发送。</p>
        </Show>
        <Show when={props.card.result}>{(result) => <Result result={result()} heading="执行结果" />}</Show>
        <Show when={props.error}><p class="form-error" role="alert">{props.error}</p></Show>
      </div>
      <Show when={editable()}>
        <footer class="task-actions">
          <div class="task-secondary-actions">
            <button class="quiet" disabled={props.pending} onClick={props.edit}>编辑</button>
            <Show when={props.card.status === 'pending'}>
              <button class="quiet" disabled={props.pending} onClick={props.hold}>挂起</button>
            </Show>
            <button class="quiet" disabled={props.pending} onClick={props.cancel}>取消任务</button>
          </div>
          <button class="button primary" disabled={props.pending || Boolean(props.blocked)} onClick={props.confirm}>
            {props.blocked ? '等待空闲' : '确认发送'}
          </button>
        </footer>
      </Show>
    </>
  )
}
