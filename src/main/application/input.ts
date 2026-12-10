export class UserError extends Error {}

export function fields(value: unknown): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    throw new UserError('输入格式有误。')
  }
  return value as Record<string, unknown>
}

export function requiredText(value: unknown, label: string, maxLength: number): string {
  if (typeof value !== 'string') throw new UserError(`请填写${label}。`)
  const text = value.normalize('NFC').trim()
  if (!text || text.length > maxLength) {
    throw new UserError(`${label}须为 1 至 ${maxLength} 个字符。`)
  }
  return text
}
