import Foundation

/// 交接记录导出（Linear / GitHub 的导出思路）：把一叠卡片写成一份 Markdown，
/// 汇报或归档时直接贴过去，不用一张一张点开抄。纯函数，方便测试。
enum CardExport {
    /// 按传入的顺序写卡片：待处理是“最老优先”，记录是“最新优先”，调用方决定顺序。
    static func markdown(projectName: String, cards: [RelayCard], roleName: (UUID) -> String?) -> String {
        var lines = ["# \(projectName) — 交接记录", "", "共 \(cards.count) 张卡片", ""]
        for card in cards {
            lines.append("## \(card.title)")
            lines.append("")
            lines.append("- 状态：\(card.status.title)")
            lines.append("- 路由：\(roleName(card.source) ?? "来源分支") → \(roleName(card.target) ?? "接收分支")")
            lines.append("- 创建：\(RelayTime.agoString(from: card.created))")
            if !card.brief.trimmed.isEmpty { lines.append("- 口令：\(card.brief)") }
            if !card.acceptance.trimmed.isEmpty { lines.append("- 验收：\(card.acceptance)") }
            lines.append("")
        }
        while lines.last?.isEmpty == true { lines.removeLast() }
        return lines.joined(separator: "\n") + "\n"
    }

    /// 单张卡的 Markdown：标题、状态、路由、创建时间、口令、验收，贴到文档或
    /// PR 描述里直接能用；口令或验收为空时不写空行。
    static func cardMarkdown(card: RelayCard, sourceName: String, targetName: String) -> String {
        var lines = ["# \(card.title)", "",
                     "- 状态：\(card.status.title)",
                     "- 路由：\(sourceName) → \(targetName)",
                     "- 创建：\(RelayTime.agoString(from: card.created))"]
        if !card.brief.trimmed.isEmpty { lines.append("- 口令：\(card.brief)") }
        if !card.acceptance.trimmed.isEmpty { lines.append("- 验收：\(card.acceptance)") }
        if !card.note.trimmed.isEmpty { lines.append("- 备注：\(card.note)") }
        return lines.joined(separator: "\n") + "\n"
    }
}
