import Foundation

/// 项目顺序（Linear / Slack 工作区排序的思路）：项目顺序决定项目菜单的
/// 列法和 ⌘⌥←/→ 循环切换的走法，以前只能按添加先后排，天天用的项目
/// 添加得晚就一直沉在下面。纯函数，方便测试。
enum ProjectOrdering {
    /// 把一个项目上移或下移一位（offset 传 -1 / 1）：挪出范围、项目不在
    /// 列表里或 offset 为 0 时原样返回，调用方拿新旧顺序比一下就知道
    /// 要不要写盘。
    static func moved(projects: [RelayProject], id: UUID, offset: Int) -> [RelayProject] {
        guard offset != 0,
              let from = projects.firstIndex(where: { $0.id == id }) else { return projects }
        let to = from + offset
        guard projects.indices.contains(to) else { return projects }
        var next = projects
        next.swapAt(from, to)
        return next
    }
}
