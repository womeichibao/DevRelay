import Foundation

/// ⌘K 快速切换（ChatGPT / Linear / Raycast 的命令面板思路）：输入几个字，
/// 在全部项目的对话分支里找，不用在侧边栏一个一个翻。纯函数做过滤，
/// 跳转本身由界面层调 store.selectProject / selectRole。
struct QuickSwitchItem: Identifiable, Sendable {
    let id: UUID
    let name: String
    let project: String
    let projectID: UUID
    let model: String
    let pending: Int
    let archived: Bool
    /// 正在执行一轮：跳过去之前就知道这个分支正在跑，不用切过去才发现。
    let running: Bool = false
}

enum QuickSwitch {
    /// 按名字、项目名或模型名过滤（忽略大小写）；空查询返回全部，
    /// 未归档的在前、归档的沉底，同组内按名字排。
    static func filter(_ items: [QuickSwitchItem], query: String) -> [QuickSwitchItem] {
        let needle = query.trimmed.lowercased()
        let filtered: [QuickSwitchItem]
        if needle.isEmpty {
            filtered = items
        } else {
            filtered = items.filter {
                "\($0.name) \($0.project) \($0.model)".lowercased().contains(needle)
            }
        }
        return filtered.sorted {
            if $0.archived != $1.archived { return !$0.archived }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }
}
