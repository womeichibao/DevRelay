import Foundation

/// 附件一览筛选偏好（Linear 视图状态的思路）：类型、发送者、排序
/// 以前每次关掉一览就回默认，天天按“图片 + 我发的 + 按大小”找截图
/// 的人每回都要重新点一遍；记进 UserDefaults，下次打开接着上次的
/// 口径，和全局搜索、交接面板筛选偏好同一条线。文件名搜索是临时
/// 找文件用的，不记。纯函数做编解码，存的值读不懂时回退到默认，
/// 不把一览筛成一片空。
struct AttachmentListPreferences: Equatable, Sendable {
    var kind: BranchAttachments.Kind = .all
    var sender: BranchAttachments.Sender = .all
    var sort: BranchAttachments.Sort = .messageOrder

    static let defaultsKey = "DevRelay.attachmentListPreferences"

    /// 编成一个字符串存：类型|发送者|排序。
    var encoded: String {
        [kind.rawValue, sender.rawValue, sort.rawValue]
            .joined(separator: "|")
    }

    /// 解码：段数不对整份回退默认；某一段读不懂只回退那一段，
    /// 其余读得懂的照用，不因为一个坏值把三项全清掉。
    static func decode(_ raw: String?) -> AttachmentListPreferences {
        guard let raw else { return AttachmentListPreferences() }
        let parts = raw.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 3 else { return AttachmentListPreferences() }
        return AttachmentListPreferences(
            kind: BranchAttachments.Kind(rawValue: parts[0]) ?? .all,
            sender: BranchAttachments.Sender(rawValue: parts[1]) ?? .all,
            sort: BranchAttachments.Sort(rawValue: parts[2]) ?? .messageOrder)
    }

    static func load() -> AttachmentListPreferences {
        decode(UserDefaults.standard.string(forKey: defaultsKey))
    }

    func save() {
        UserDefaults.standard.set(encoded, forKey: Self.defaultsKey)
    }
}
