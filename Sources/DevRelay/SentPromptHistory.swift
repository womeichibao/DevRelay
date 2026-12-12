import Foundation

/// 已发口令历史的持久化（Slack ↑ 回忆的思路）：输入框为空时按 ↑
/// 找回上一条发过的口令，以前只记在内存里，切个分支回来、重启
/// 应用就没了，同一句口令还得重新敲。按分支记进 UserDefaults，
/// 和输入框草稿同一条线；每分支最多 50 条，只记发成功的。
enum SentPromptHistory {
    static let defaultsKey = "DevRelay.sentPromptHistory"
    static let maximumCount = 50

    /// 记一条发出去的口令：先 trim，空的不记；超过上限时丢最旧的，
    /// 和以前只记内存时的口径一致（不去重，连发两遍就记两条）。
    static func appending(_ text: String, to history: [String]) -> [String] {
        let trimmed = text.trimmed
        guard !trimmed.isEmpty else { return history }
        var next = history
        next.append(trimmed)
        if next.count > maximumCount { next.removeFirst(next.count - maximumCount) }
        return next
    }

    /// 存之前先过滤：空历史不进字典，免得删掉的分支还留一份空记录。
    static func saving(_ histories: [UUID: [String]]) -> [String: [String]] {
        var saved: [String: [String]] = [:]
        for (id, history) in histories where !history.isEmpty {
            saved[id.uuidString] = history
        }
        return saved
    }

    /// 读回来：键不是合法 UUID、或历史为空的都跳过，脏数据不进输入框。
    static func loading(_ saved: [String: [String]]) -> [UUID: [String]] {
        var histories: [UUID: [String]] = [:]
        for (key, history) in saved where !history.isEmpty {
            if let id = UUID(uuidString: key) { histories[id] = history }
        }
        return histories
    }

    static func load(for roleID: UUID) -> [String] {
        loading(loadAll())[roleID] ?? []
    }

    /// 存一个分支的历史：读出全部、换掉这一份再写回，别把别的
    /// 分支的历史冲掉；历史为空时把这一份删掉。
    static func save(_ history: [String], for roleID: UUID) {
        var histories = loading(loadAll())
        histories[roleID] = history.isEmpty ? nil : history
        UserDefaults.standard.set(saving(histories), forKey: defaultsKey)
    }

    private static func loadAll() -> [String: [String]] {
        let raw = UserDefaults.standard.dictionary(forKey: defaultsKey) ?? [:]
        var saved: [String: [String]] = [:]
        for (key, value) in raw {
            if let history = value as? [String] { saved[key] = history }
        }
        return saved
    }
}
