export const builtInRoles = [
  { kind: 'business', name: '主业务', description: '整理需求、编写验收条件和创建任务卡' },
  { kind: 'developer', name: '开发', description: '按已确认的任务实施并回传开发结果' },
  { kind: 'tester', name: '测试', description: '执行验收并记录验证结果' },
  { kind: 'fixer', name: '改 Bug', description: '排查缺陷、提交修复并说明回归范围' },
] as const

export type RoleKind = typeof builtInRoles[number]['kind'] | 'custom'
