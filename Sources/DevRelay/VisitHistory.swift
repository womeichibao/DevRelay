import Foundation

/// 看过的一个分支（项目 + 分支）：访问历史里的一格。
struct VisitEntry: Equatable, Sendable {
    let projectID: UUID
    let roleID: UUID
}

/// 分支访问历史（浏览器 / VS Code 后退前进的思路）：在几个项目、
/// 几个分支之间来回跳着看时，⌘[ 直接退回刚才看的那个分支，
/// ⌘] 再前进回来，不用在侧边栏和项目菜单里重新翻、也不用开
/// ⌘K 敲字。只记内存，不进磁盘；纯逻辑，方便测试。
struct VisitHistory: Equatable, Sendable {
    private(set) var entries: [VisitEntry] = []
    private(set) var index = -1
    /// 最多记多少格：来回跳只用得上最近几格，记太多只会让
    /// 后退一路退回很久以前看过的分支。
    static let capacity = 50

    var current: VisitEntry? {
        entries.indices.contains(index) ? entries[index] : nil
    }

    /// 记一次访问：和当前格一样就不重复记（点开已经在看的分支
    /// 不算新的一步）；后退之后再去新分支，前进的那截作废，
    /// 和浏览器一样；超过上限丢最旧的。
    mutating func record(_ entry: VisitEntry) {
        guard current != entry else { return }
        if index < entries.count - 1 {
            entries.removeSubrange((index + 1)...)
        }
        entries.append(entry)
        index = entries.count - 1
        if entries.count > Self.capacity {
            let excess = entries.count - Self.capacity
            entries.removeFirst(excess)
            index -= excess
        }
    }

    /// 能不能后退：当前格之前还有没被删掉的分支才算。分支或
    /// 项目删了之后那格跳不过去，菜单项不该亮着点了没反应。
    func canGoBack(valid: (VisitEntry) -> Bool) -> Bool {
        guard index > 0 else { return false }
        return entries[..<index].contains(where: valid)
    }

    /// 能不能前进：同后退，当前格之后还有没被删掉的分支才算。
    func canGoForward(valid: (VisitEntry) -> Bool) -> Bool {
        guard index < entries.count - 1 else { return false }
        return entries[(index + 1)...].contains(where: valid)
    }

    /// 后退一格：跳过已被删掉的分支，落到之前最近一个还在的；
    /// 没有可退的就返回 nil、位置不动。
    mutating func goBack(valid: (VisitEntry) -> Bool) -> VisitEntry? {
        var target = index - 1
        while target >= 0 {
            if valid(entries[target]) {
                index = target
                return entries[target]
            }
            target -= 1
        }
        return nil
    }

    /// 前进一格：同后退，跳过已被删掉的分支。
    mutating func goForward(valid: (VisitEntry) -> Bool) -> VisitEntry? {
        var target = index + 1
        while target < entries.count {
            if valid(entries[target]) {
                index = target
                return entries[target]
            }
            target += 1
        }
        return nil
    }
}
