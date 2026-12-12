import Foundation

/// ⌘K 快速切换里的“最近”（Raycast / Linear 的最近使用思路）：刚点过的分支
/// 下次切换不用再敲字，直接在面板顶部点一下。最近列表存在 UserDefaults，
/// 和输入框草稿同款做法；只记分支 ID，分支删了或改名后按当前数据过滤，
/// 脏数据进不来。纯函数做排序与过滤，方便测试。
enum RecentRoles {
    static let defaultsKey = "DevRelay.recentRoles"
    static let maximum = 5

    /// 记一次使用：刚用的排最前面，重复的只留一份，最多留 5 个。
    static func record(_ ids: [UUID], id: UUID) -> [UUID] {
        Array(([id] + ids.filter { $0 != id }).prefix(maximum))
    }

    /// 读回来：键不是合法 UUID 的跳过；超过 5 个的只留前面 5 个。
    static func loading(_ saved: [String]) -> [UUID] {
        Array(saved.compactMap { UUID(uuidString: $0) }.prefix(maximum))
    }

    static func load() -> [UUID] {
        let saved = UserDefaults.standard.stringArray(forKey: defaultsKey) ?? []
        return loading(saved)
    }

    static func save(_ ids: [UUID]) {
        UserDefaults.standard.set(ids.map(\.uuidString), forKey: defaultsKey)
    }

    /// 按最近顺序挑出还在的分支：删掉的分支跳过，不在的 ID 不显示。
    static func recentItems(_ items: [QuickSwitchItem], ids: [UUID]) -> [QuickSwitchItem] {
        ids.compactMap { id in items.first { $0.id == id } }
    }

    /// 单条移除（Raycast 最近列表可删单条的思路）：一次性的分支占着最近
    /// 位置时，只拿掉这一条，其余顺序不变；不在列表里时原样返回。
    static func removing(_ ids: [UUID], id: UUID) -> [UUID] {
        ids.filter { $0 != id }
    }
}
