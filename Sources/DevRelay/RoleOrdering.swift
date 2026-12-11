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
}
