import Foundation

/// 侧边栏分支顺序（Slack / Linear 的钉选思路）：置顶的分支排在前面，
// 组内保持原有顺序。Swift 的 sorted 不保证稳定，用下标兜底；
// 归档的分支由调用方另外分组，不在这里处理。纯函数，方便测试。
enum RoleOrdering {
    static func sorted(_ roles: [RelayRole]) -> [RelayRole] {
        roles.enumerated().sorted {
            if $0.element.pinned != $1.element.pinned { return $0.element.pinned }
            return $0.offset < $1.offset
        }.map(\.element)
    }

    /// 拖拽后列表里的新顺序（Slack / Linear 的侧边栏拖拽思路）：把拖着的
    /// 分支移到目标分支前面；拖到自己身上、拖的或目标不在列表里时原样返回。
    /// 只改列表里的相对顺序，不改置顶状态——置顶组和非置顶组各自排，
    /// 跨组拖动时拖的分支留在自己那组里，不会因为拖一下就置顶或取消置顶。
    static func moved(roles: [RelayRole], from draggedID: UUID, before targetID: UUID) -> [RelayRole] {
        guard draggedID != targetID,
              let from = roles.firstIndex(where: { $0.id == draggedID }),
              let to = roles.firstIndex(where: { $0.id == targetID }) else { return roles }
        var next = roles
        let dragged = next.remove(at: from)
        let insertAt = from < to ? to - 1 : to
        next.insert(dragged, at: insertAt)
        return next
    }

    /// 把一个分支上移或下移一位（Linear / Slack 侧边栏排序的
    /// 键盘思路）：拖拽排顺序在侧边栏藏着或分支多时不好拖，
    /// 键盘挪一位更稳。只在同组内挪——置顶组和非置顶组各自
    /// 排，挪到组边界就停，不会因为挪一下就置顶或取消置顶；
    /// 挪出范围、分支不在列表里或 offset 为 0 时原样返回，
    /// 调用方拿新旧顺序比一下就知道要不要写盘。
    static func moved(roles: [RelayRole], id: UUID, offset: Int) -> [RelayRole] {
        guard offset != 0,
              let from = roles.firstIndex(where: { $0.id == id }) else { return roles }
        let to = from + offset
        guard roles.indices.contains(to), roles[to].pinned == roles[from].pinned else { return roles }
        var next = roles
        next.swapAt(from, to)
        return next
    }
}
