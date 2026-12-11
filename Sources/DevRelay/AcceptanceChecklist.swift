import Foundation

/// 卡片验收清单（Linear / GitHub 的任务清单思路）：验收条件按行拆成可勾选的项，
/// 审卡时一项一项打勾，漏项一眼看到。勾选状态存在卡片上，随卡片进磁盘。
/// 纯函数做拆分与切换，方便测试。
struct AcceptanceChecklistItem: Equatable, Sendable {
    let index: Int
    let text: String
    let checked: Bool
}

enum AcceptanceChecklist {
    /// 把验收条件按行拆成清单项：去掉每行开头的 "- "、"• "、"* "、
    /// "1. "、"1) " 标记，空行跳过；一行就是一项。
    /// 没有验收条件时返回空，界面上不显示清单。
    static func items(from acceptance: String, checked: Set<Int>) -> [AcceptanceChecklistItem] {
        var items: [AcceptanceChecklistItem] = []
        for line in acceptance.components(separatedBy: .newlines) {
            let text = stripped(line)
            guard !text.isEmpty else { continue }
            items.append(AcceptanceChecklistItem(index: items.count, text: text,
                                                 checked: checked.contains(items.count)))
        }
        return items
    }

    private static func stripped(_ line: String) -> String {
        let text = line.trimmed
        for marker in ["- ", "• ", "* "] {
            if text.hasPrefix(marker) { return String(text.dropFirst(marker.count)).trimmed }
        }
        var digits = 0
        var index = text.startIndex
        while index < text.endIndex, text[index].isNumber {
            digits += 1
            index = text.index(after: index)
        }
        if digits >= 1, digits <= 2, index < text.endIndex, text[index] == "." || text[index] == ")" {
            let rest = String(text[text.index(after: index)...]).trimmed
            if !rest.isEmpty { return rest }
        }
        return text
    }

    /// 勾选 / 取消勾选一项：返回新的已勾选下标集合，不改原来的。
    static func toggled(_ checked: Set<Int>, index: Int) -> Set<Int> {
        var next = checked
        if next.contains(index) { next.remove(index) } else { next.insert(index) }
        return next
    }

    /// 验收进度（Linear / GitHub 的任务清单进度思路）：已勾选占全部的比例，
    /// 0 到 1 之间；没有清单项时为 0，界面上不显示进度条。
    static func progress(items: [AcceptanceChecklistItem]) -> Double {
        guard !items.isEmpty else { return 0 }
        return Double(items.filter(\.checked).count) / Double(items.count)
    }
}
