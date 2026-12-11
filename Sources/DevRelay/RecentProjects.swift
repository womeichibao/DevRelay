import Foundation

/// 项目菜单里的“最近”（Raycast / Linear 的最近使用思路）：刚打开的项目
/// 下次切换不用在菜单里翻，直接在顶部点一下。最近列表存在 UserDefaults，
/// 和最近分支同款做法；只记项目 ID，项目删了按当前数据过滤，脏数据进不来。
/// 纯函数做排序与过滤，方便测试。
enum RecentProjects {
    static let defaultsKey = "DevRelay.recentProjects"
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

    /// 按最近顺序挑出还在的项目：删掉的项目跳过，不在的 ID 不显示。
    static func recentItems(_ projects: [RelayProject], ids: [UUID]) -> [RelayProject] {
        ids.compactMap { id in projects.first { $0.id == id } }
    }
}
