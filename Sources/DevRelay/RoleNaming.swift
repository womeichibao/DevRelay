import Foundation

/// 复制分支时的新名字（Slack / Linear 的复制思路）：同名对话不让建，
/// 副本默认叫“开发 副本”，重名了再往后加数字，直到不重名为止。
enum RoleNaming {
    static func copyName(for base: String, existing: [String]) -> String {
        let base = base.trimmed.isEmpty ? "分支" : base.trimmed
        let first = "\(base) 副本"
        guard existing.contains(first) else { return first }
        var number = 2
        while existing.contains("\(base) 副本 \(number)") { number += 1 }
        return "\(base) 副本 \(number)"
    }
}
