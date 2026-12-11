import Foundation

/// 输入框草稿的持久化（ChatGPT / Linear 的草稿思路）：切分支不丢字靠内存
/// 里的 composerDrafts，重启应用不丢字靠 UserDefaults，按分支记。
/// 每次按键都写 UserDefaults：写的是内存里的偏好表，系统择机落盘，
/// 不是每次都写磁盘文件。空草稿不存：发完清空时对应分支的草稿也就清了。
enum ComposerDrafts {
    static let defaultsKey = "DevRelay.composerDrafts"

    /// 存之前先过滤：空草稿不进字典，免得重启后又冒出已发完的空输入框。
    static func saving(_ drafts: [UUID: String]) -> [String: String] {
        var saved: [String: String] = [:]
        for (id, text) in drafts where !text.isEmpty { saved[id.uuidString] = text }
        return saved
    }

    /// 读回来：键不是合法 UUID、或值为空的都跳过，脏数据不进输入框。
    static func loading(_ saved: [String: String]) -> [UUID: String] {
        var drafts: [UUID: String] = [:]
        for (key, text) in saved where !text.isEmpty {
            if let id = UUID(uuidString: key) { drafts[id] = text }
        }
        return drafts
    }

    static func load() -> [UUID: String] {
        let raw = UserDefaults.standard.dictionary(forKey: defaultsKey) ?? [:]
        var saved: [String: String] = [:]
        for (key, value) in raw { if let text = value as? String { saved[key] = text } }
        return loading(saved)
    }

    static func save(_ drafts: [UUID: String]) {
        UserDefaults.standard.set(saving(drafts), forKey: defaultsKey)
    }

    /// 该分支有没有没发出去的草稿：侧边栏上给个“草稿”标记，切走的分支
    /// 里还留着半句话时不用点进去才发现；只有空白不算草稿。
    static func hasDraft(for roleID: UUID, in drafts: [UUID: String]) -> Bool {
        drafts[roleID]?.trimmed.isEmpty == false
    }
}
