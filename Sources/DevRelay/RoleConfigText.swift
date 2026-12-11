import Foundation

/// 分支配置的文本版（VS Code 复制设置的思路）：同一个分支的配置要在别的
/// 项目里再建一条时，不用一个个字段对着抄，点一下整段进剪贴板，贴过去
/// 对照着建。复制分支只能在同一个项目里复制，跨项目建同配置分支时用这个。
/// 纯函数，方便测试；复制由界面层做。
enum RoleConfigText {
    static func summary(for role: RelayRole) -> String {
        var lines = [
            "分支：\(role.name)",
            "角色：\(role.kind.title)",
            "提供方：\(role.provider.title)",
            "模型：\(role.model.isEmpty ? "（默认）" : role.model)",
        ]
        if !role.note.trimmed.isEmpty { lines.append("备注：\(role.note)") }
        if !role.instructions.trimmed.isEmpty {
            lines.append("")
            lines.append("提示词：")
            lines.append(role.instructions)
        }
        return lines.joined(separator: "\n")
    }

    /// 导出配置时的建议文件名：分支名里的 / \ : 进不了文件名，换成 -，
    /// 空名字给个“分支”，免得保存面板里出现空文件名。
    static func filename(for role: RelayRole) -> String {
        let name = role.name.trimmed
        let safe = name.isEmpty ? "分支" : String(name.map { "/\\:".contains($0) ? "-" : $0 })
        return "\(safe)-分支配置.txt"
    }
}
