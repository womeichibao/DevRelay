import Foundation

/// 斜杠快捷指令（Slack 的 / 命令）：在输入框里敲 `/` 唤出常用口令模板，
/// 选一个就把模板填进输入框，再补几个字就能发。模板都是 DevRelay 自己的
/// 高频口令，不是通用聊天指令；选指令只是填文本，真正发送前仍由用户确认。
struct SlashCommand: Identifiable, Sendable {
    let id: String
    let name: String
    let hint: String
    let template: String
}

enum SlashCommands {
    static let all: [SlashCommand] = [
        SlashCommand(
            id: "assign",
            name: "/派单",
            hint: "让当前 AI 生成一张任务卡",
            template: "请生成一张任务卡，实施，并附上验收条件。"
        ),
        SlashCommand(
            id: "review",
            name: "/复查",
            hint: "按验收条件复查最近一次交付",
            template: "请按验收条件复查本分支最近一次交付，列出通过项、失败项和复现步骤。"
        ),
        SlashCommand(
            id: "summary",
            name: "/总结",
            hint: "总结本分支的进展与待办",
            template: "请总结本分支到目前为止的进展、已确认的决策和待处理的事项。"
        ),
        SlashCommand(
            id: "handoff",
            name: "/交接",
            hint: "整理内容，生成发给主业务的合并卡",
            template: "请整理本分支已确认的内容，生成一张发给主业务的合并任务卡，写入子 PRD 路径、关键决策、验收条件与需核对的事项。"
        ),
        SlashCommand(
            id: "test",
            name: "/测试",
            hint: "按验收条件跑回归并汇报结果",
            template: "请按验收条件编写或运行回归测试，并汇报通过项与失败项。"
        ),
    ]

    /// 输入框里光标前的 `/xxx`：斜杠必须在行首或空白之后，斜杠后不能有空白或换行。
    /// 返回待替换的范围（包含斜杠）和斜杠后的查询词；没有斜杠指令时返回 nil。
    static func query(in text: String, at cursor: NSRange?) -> (range: NSRange, query: String)? {
        guard let cursor, cursor.location <= text.utf16.count else { return nil }
        let end = String.Index(utf16Offset: cursor.location, in: text)
        let before = text[..<end]
        guard let slash = before.lastIndex(of: "/") else { return nil }
        let prefix = before[..<slash]
        if let last = prefix.last, !last.isWhitespace { return nil }
        let typed = String(before[slash...].dropFirst())
        guard !typed.contains(where: { $0.isWhitespace || $0.isNewline }) else { return nil }
        return (NSRange(slash..<end, in: text), typed)
    }

    /// 建议列表最多露几行：内置指令 5 条，常用口令攒多了敲 `/` 时
    /// 不能把输入框顶到没地方看对话；敲几个字筛下去就都找得到。
    static let maximumSuggestions = 8

    /// 按斜杠后已敲的词过滤指令：空词返回全部，前缀匹配优先，其次是名字里包含。
    /// 常用口令模板也一起进建议（Raycast / Slack Snippets 进斜杠菜单的
    /// 思路）：模板以前只能点输入框旁的菜单插入，键盘流敲 `/` 选不到；
    /// 现在按模板标题筛，选一条把正文填进输入框，和内置指令同一条路。
    /// 内置指令排在前面，模板跟在后面，总数封顶，免得列表太长。
    static func matching(_ query: String, templates: [PromptTemplate] = []) -> [SlashCommand] {
        let needle = query.trimmed.lowercased()
        let builtIns: [SlashCommand]
        if needle.isEmpty {
            builtIns = all
        } else {
            let byPrefix = all.filter { $0.name.dropFirst().lowercased().hasPrefix(needle) }
            let byContains = all.filter {
                !$0.name.dropFirst().lowercased().hasPrefix(needle)
                    && ($0.name.lowercased().contains(needle) || $0.hint.contains(query))
            }
            builtIns = byPrefix + byContains
        }
        let templateCommands = templates
            .filter { needle.isEmpty || $0.title.lowercased().contains(needle) }
            .map { SlashCommand(id: "template-\($0.id.uuidString)",
                                name: "/\($0.title)", hint: templateHint(body: $0.body),
                                template: $0.body) }
        return Array((builtIns + templateCommands).prefix(maximumSuggestions))
    }

    /// 模板建议行右边的说明（Raycast Snippets 列表带正文预览的思路）：
    /// 以前每条模板都写“常用口令”，标题相近的几条分不清选下去会填
    /// 什么；改成正文第一行非空行，选之前先看到要填的话。太长截断，
    /// 正文是空的退回“常用口令”，不留空白行。
    static func templateHint(body: String) -> String {
        let first = body.components(separatedBy: .newlines)
            .map(\.trimmed).first { !$0.isEmpty } ?? ""
        return first.isEmpty ? "常用口令" : first.capped(28)
    }
}
