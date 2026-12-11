import Foundation

enum ConversationMentions {
    struct Query {
        let range: NSRange
        let recipients: [RelayRole]
    }

    struct Handoff {
        let targetIDs: [UUID]
        let brief: String
    }

    static func eligible(in project: RelayProject, excluding source: UUID) -> [RelayRole] {
        project.roles.filter { !$0.archived && $0.id != source }
    }

    static func query(in text: String, at caret: NSRange?, recipients: [RelayRole]) -> Query? {
        guard let caret, caret.length == 0, let position = Range(caret, in: text)?.lowerBound,
              let start = text[..<position].lastIndex(of: "@"), isMentionStart(start, in: text) else { return nil }
        let prefix = text[text.index(after: start)..<position]
        let matches = recipients.filter { $0.name.lowercased().hasPrefix(prefix.lowercased()) }
        let existing = match(in: text, from: start, recipients: matches.sorted { $0.name.count > $1.name.count })
        let end = max(position, existing?.range.upperBound ?? position)
        return Query(range: NSRange(start..<end, in: text), recipients: matches)
    }

    static func handoff(in text: String, recipients: [RelayRole]) -> Handoff {
        let ordered = recipients.sorted { $0.name.count > $1.name.count }
        var targets: [UUID] = []
        var brief = ""
        var remainingStart = text.startIndex
        for index in text.indices where text[index] == "@" && index >= remainingStart && isMentionStart(index, in: text) {
            guard let mention = match(in: text, from: index, recipients: ordered) else { continue }
            if !targets.contains(mention.role.id) { targets.append(mention.role.id) }
            brief += text[remainingStart..<index]
            remainingStart = mention.range.upperBound
        }
        brief += text[remainingStart...]
        return Handoff(targetIDs: targets, brief: brief.trimmingCharacters(in: .whitespacesAndNewlines.union(
            CharacterSet(charactersIn: "：:，,")
        )))
    }

    /// 输入框上方的一行提示：@ 了谁、发送后会请 AI 给谁生成待确认交接；
    /// 口令一长就容易忘了 @ 的是谁，发送前看一眼，不用等 AI 建了卡才发现
    /// 提错了人。没有 @ 提及时返回 nil，不显示。纯函数，方便测试。
    static func targetSummary(for text: String, in project: RelayProject, excluding source: UUID) -> String? {
        let targets = handoff(in: text, recipients: eligible(in: project, excluding: source)).targetIDs
        guard !targets.isEmpty else { return nil }
        let names = targets.compactMap { project.role($0)?.name }
        guard !names.isEmpty else { return nil }
        return "将请 AI 生成交接给：\(names.joined(separator: "、"))"
    }

    private static func match(in text: String, from index: String.Index, recipients: [RelayRole])
        -> (role: RelayRole, range: Range<String.Index>)? {
        let nameStart = text.index(after: index)
        for role in recipients {
            guard let name = text.range(of: role.name, options: [.anchored, .caseInsensitive],
                                        range: nameStart..<text.endIndex) else { continue }
            if name.upperBound == text.endIndex ||
                text[name.upperBound].isWhitespace || text[name.upperBound].isPunctuation {
                return (role, index..<name.upperBound)
            }
        }
        return nil
    }

    private static func isMentionStart(_ index: String.Index, in text: String) -> Bool {
        guard index > text.startIndex else { return true }
        let previous = text[text.index(before: index)]
        return !previous.isASCII || !(previous.isLetter || previous.isNumber || ".+_-@".contains(previous))
    }
}
