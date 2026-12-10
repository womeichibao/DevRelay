import { Show } from 'solid-js'
import type { RoleKind } from '../shared/roles'
import business from './assets/business.webp'
import developer from './assets/developer.webp'
import tester from './assets/tester.webp'
import fixer from './assets/fixer.webp'

const portraits = { business, developer, tester, fixer, custom: undefined }

export function Avatar(props: { kind: RoleKind; name: string; size?: 'small' | 'large' }) {
  return (
    <span class="avatar" classList={{ 'avatar-small': props.size === 'small', 'avatar-large': props.size === 'large' }} aria-hidden="true">
      <Show when={portraits[props.kind]} fallback={<span class="avatar-initial">{Array.from(props.name)[0]}</span>}>
        {(portrait) => <img src={portrait()} alt="" />}
      </Show>
    </span>
  )
}
