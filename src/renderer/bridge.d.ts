import type { DevRelayApi } from '../shared/bridge'

declare global {
  interface Window {
    devRelay: DevRelayApi
  }
}
