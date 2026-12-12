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

    /// 是否还有没勾完的验收项（Linear / GitHub 任务清单只看
    /// 未完成项的思路）：有验收条件且没全部勾上才算未完成；
    /// 没写验收条件的卡不算——没有清单可勾，不该混进
    /// “验收未完成”里催。纯函数，方便测试。
    static func hasUnchecked(acceptance: String, checked: Set<Int>) -> Bool {
        let list = items(from: acceptance, checked: checked)
        return !list.isEmpty && !allChecked(checked, count: list.count)
    }

    /// 勾选 / 取消勾选一项：返回新的已勾选下标集合，不改原来的。
    static func toggled(_ checked: Set<Int>, index: Int) -> Set<Int> {
        var next = checked
        if next.contains(index) { next.remove(index) } else { next.insert(index) }
        return next
    }

    /// 是否全部勾选：清单为空时为 false，免得空清单也显示“全部取消”；
    /// 旧的勾选里超出清单范围的下标不算数，只看 0..<count 是不是都在里面。
    static func allChecked(_ checked: Set<Int>, count: Int) -> Bool {
        guard count > 0 else { return false }
        return Set(0..<count).isSubset(of: checked)
    }

    /// 全选 / 全不选：还没全勾上时返回全部下标，全勾上了返回空集合；
    /// 旧的勾选里超出清单范围的下标顺手丢掉。
    static func toggledAll(_ checked: Set<Int>, count: Int) -> Set<Int> {
        allChecked(checked, count: count) ? [] : Set(0..<count)
    }

    /// 验收进度（Linear / GitHub 的任务清单进度思路）：已勾选占全部的比例，
    /// 0 到 1 之间；没有清单项时为 0，界面上不显示进度条。
    static func progress(items: [AcceptanceChecklistItem]) -> Double {
        guard !items.isEmpty else { return 0 }
        return Double(items.filter(\.checked).count) / Double(items.count)
    }

    /// 未完成项的清单文本（Linear / GitHub 把未完成项带走的思路）：
    /// 审卡发现还有几项没过，想贴回对话或文档里催改，以前只能逐行抄；
    /// 只列没勾的，每行“- ”开头，贴出去就是一份现成的清单；
    /// 全勾上了返回空，界面上不给入口。
    static func uncheckedText(items: [AcceptanceChecklistItem]) -> String {
        items.filter { !$0.checked }
            .map { "- \($0.text)" }
            .joined(separator: "\n")
    }

    /// 单条验收项的清单文本（GitHub 任务清单的思路）：只想把
    /// 这一项贴回对话催改时，右键复制这一条，不用复制全部再删；
    /// 和全部文本同一口径，勾没勾都带上。
    static func line(item: AcceptanceChecklistItem) -> String {
        "- [\(item.checked ? "x" : " ")] \(item.text)"
    }

    /// 全部验收项的清单文本（GitHub 任务清单的思路）：审完想把整份
    /// 验收结果贴到汇报或文档里时，勾没勾都要带上，每行“- [x]”或
    /// “- [ ]”开头，贴到 Markdown 里就是一份现成的任务清单；
    /// 空清单时为空，界面上不给入口。
    static func allText(items: [AcceptanceChecklistItem]) -> String {
        items.map { line(item: $0) }
            .joined(separator: "\n")
    }

    /// 一张卡的整份验收清单文本（GitHub 任务清单的思路）：卡片行
    /// 右键复制验收条件时直接从卡上的验收原文和勾选下标算，和卡片
    /// 详情里“复制全部”同一口径，勾没勾都带上；没写验收条件时
    /// 为空，界面上不给入口。
    static func text(acceptance: String, checked: Set<Int>) -> String {
        allText(items: items(from: acceptance, checked: checked))
    }
}
