import { createSignal, Show } from 'solid-js'
import type { Role } from '../shared/project'
import { errorText } from './task-dialogs'

export function CodexBindingForm(props: { projectId: string; role: Role; refresh: () => Promise<void> }) {
  const [saving, setSaving] = createSignal(false)
  const [saved, setSaved] = createSignal(false)
  const [error, setError] = createSignal('')

  async function save(event: SubmitEvent & { currentTarget: HTMLFormElement }) {
    event.preventDefault()
    if (saving()) return
    const data = new FormData(event.currentTarget)
    setSaving(true)
    setSaved(false)
    setError('')
    try {
      await window.devRelay.bindCodexChat({
        projectId: props.projectId,
        chatId: props.role.chatId,
        storageDirectory: String(data.get('storageDirectory')),
        threadId: String(data.get('threadId')),
      })
      await props.refresh()
      setSaved(true)
    } catch (error) {
      setError(errorText(error))
    } finally {
      setSaving(false)
    }
  }

  return (
    <form class="codex-binding" aria-labelledby="codex-binding-title" onSubmit={save} onInput={() => setSaved(false)}>
      <h3 id="codex-binding-title">Codex 会话绑定</h3>
      <label>Codex 存储目录
        <input name="storageDirectory" value={props.role.codexStorageNamespace ?? ''}
          required maxLength={4096} autocomplete="off" spellcheck={false} disabled={saving()}
          placeholder="/Users/用户名/.codex" />
      </label>
      <label>原生会话 ID
        <input name="threadId" value={props.role.codexThreadId ?? ''}
          required maxLength={100} autocomplete="off" spellcheck={false} disabled={saving()} />
      </label>
      <Show when={error()}><p class="form-error" role="alert">{error()}</p></Show>
      <div class="codex-binding-actions">
        <button type="submit" class="button primary" disabled={saving()}>
          {saving() ? '保存中…' : '保存绑定'}
        </button>
        <Show when={saved()}><span role="status">绑定已保存</span></Show>
      </div>
    </form>
  )
}
