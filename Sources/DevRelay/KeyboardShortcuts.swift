import Foundation

/// 快捷键一览（Raycast / Linear 的命令面板都配一张快捷键表）：快捷键越攒越多，
/// 没地方查就等于没有。纯数据，方便测试；表单在 WorkspaceForms.swift。
struct KeyboardShortcutItem: Identifiable, Sendable {
    let id: String
    let keys: String
    let action: String
}

enum KeyboardShortcuts {
    static let all: [KeyboardShortcutItem] = [
        KeyboardShortcutItem(id: "search", keys: "⌘F", action: "在对话内搜索"),
        KeyboardShortcutItem(id: "find-next", keys: "⌘G", action: "下一个匹配"),
        KeyboardShortcutItem(id: "find-previous", keys: "⇧⌘G", action: "上一个匹配"),
        KeyboardShortcutItem(id: "global-search", keys: "⌘⇧F", action: "在全部对话分支里搜索"),
        KeyboardShortcutItem(id: "pending-overview", keys: "⌘⇧T", action: "查看全部项目的待确认交接"),
        KeyboardShortcutItem(id: "review-next-pending", keys: "⌘⇧P", action: "审下一张待确认卡"),
        KeyboardShortcutItem(id: "starred-overview", keys: "⌘⇧S", action: "查看全部项目的收藏消息"),
        KeyboardShortcutItem(id: "attachments", keys: "⌘⇧A", action: "查看本分支发过的所有附件"),
        KeyboardShortcutItem(id: "next-unread", keys: "⌘⇧U", action: "跳到下一个有未读的分支"),
        KeyboardShortcutItem(id: "prev-unread", keys: "⌘⌥⇧U", action: "跳到上一个有未读的分支"),
        KeyboardShortcutItem(id: "visit-back", keys: "⌘[", action: "后退到上一个看过的分支"),
        KeyboardShortcutItem(id: "visit-forward", keys: "⌘]", action: "前进到下一个看过的分支"),
        KeyboardShortcutItem(id: "go-business", keys: "⌘⌥0", action: "回到主业务分支"),
        KeyboardShortcutItem(id: "confirm-card", keys: "⌘↩", action: "在卡片详情里确认发送"),
        KeyboardShortcutItem(id: "switcher", keys: "⌘K", action: "快速切换分支"),
        KeyboardShortcutItem(id: "project-prev", keys: "⌘⌥←", action: "上一个项目"),
        KeyboardShortcutItem(id: "project-next", keys: "⌘⌥→", action: "下一个项目"),
        KeyboardShortcutItem(id: "project-number", keys: "⌘1 – ⌘9", action: "按序号切换到第几个项目"),
        KeyboardShortcutItem(id: "role-number", keys: "⌘⌥1 – ⌘⌥9", action: "按序号切换到第几个分支"),
        KeyboardShortcutItem(id: "role-prev", keys: "⌘⌥↑", action: "上一个分支"),
        KeyboardShortcutItem(id: "role-next", keys: "⌘⌥↓", action: "下一个分支"),
        KeyboardShortcutItem(id: "slash", keys: "/", action: "唤出快捷指令"),
        KeyboardShortcutItem(id: "mention", keys: "@", action: "提及会话，交接给其他分支"),
        KeyboardShortcutItem(id: "history", keys: "↑", action: "输入框为空时找回上一条口令"),
        KeyboardShortcutItem(id: "send", keys: "回车", action: "发送消息（可在“显示”菜单关掉，改用 ⌘+回车）"),
        KeyboardShortcutItem(id: "newline", keys: "Ctrl+回车", action: "换行"),
        KeyboardShortcutItem(id: "newline-shift", keys: "Shift+回车", action: "换行"),
        KeyboardShortcutItem(id: "send-command", keys: "⌘+回车", action: "发送消息"),
        KeyboardShortcutItem(id: "toggle-enter-sends", keys: "⌘⌥↩", action: "切换回车发送"),
        KeyboardShortcutItem(id: "cancel-turn", keys: "⌘.", action: "停止当前轮次"),
        KeyboardShortcutItem(id: "stop-all", keys: "⌘⌥.", action: "停止全部轮次"),
        KeyboardShortcutItem(id: "new-role", keys: "⌘N", action: "新建对话分支"),
        KeyboardShortcutItem(id: "new-project", keys: "⇧⌘N", action: "新建项目"),
        KeyboardShortcutItem(id: "focus-composer", keys: "⌘L", action: "聚焦输入框"),
        KeyboardShortcutItem(id: "toggle-handoff-pane", keys: "⌘⌥I", action: "隐藏/显示右侧交接面板"),
        KeyboardShortcutItem(id: "toggle-sidebar", keys: "⌘B", action: "隐藏/显示侧边栏"),
        KeyboardShortcutItem(id: "scroll-top", keys: "⌘↑", action: "跳到对话顶部"),
        KeyboardShortcutItem(id: "scroll-bottom", keys: "⌘↓", action: "跳到对话底部"),
        KeyboardShortcutItem(id: "next-starred", keys: "⌘⇧J", action: "跳到下一条收藏消息"),
        KeyboardShortcutItem(id: "prev-starred", keys: "⌘⌥⇧J", action: "跳到上一条收藏消息"),
        KeyboardShortcutItem(id: "next-own", keys: "⌘⇧M", action: "跳到下一条自己发的口令"),
        KeyboardShortcutItem(id: "prev-own", keys: "⌘⌥⇧M", action: "跳到上一条自己发的口令"),
        KeyboardShortcutItem(id: "next-handoff", keys: "⌘⇧H", action: "跳到下一条交接消息"),
        KeyboardShortcutItem(id: "prev-handoff", keys: "⌘⌥⇧H", action: "跳到上一条交接消息"),
        KeyboardShortcutItem(id: "next-attachment", keys: "⌘⇧E", action: "跳到下一条带附件的消息"),
        KeyboardShortcutItem(id: "prev-attachment", keys: "⌘⌥⇧E", action: "跳到上一条带附件的消息"),
        KeyboardShortcutItem(id: "regenerate", keys: "⌘⇧R", action: "重新生成最后一条回复"),
        KeyboardShortcutItem(id: "copy-last-reply", keys: "⌘⇧C", action: "复制最后一条 AI 回复"),
        KeyboardShortcutItem(id: "copy-last-reply-plain", keys: "⌘⌥Y", action: "复制最后一条 AI 回复为纯文本"),
        KeyboardShortcutItem(id: "copy-last-prompt", keys: "⌘⌥⇧C", action: "复制最后一条自己发的口令"),
        KeyboardShortcutItem(id: "star-last-reply", keys: "⌘⌥⇧S", action: "收藏/取消收藏最后一条 AI 回复"),
        KeyboardShortcutItem(id: "star-last-prompt", keys: "⌘⌥F", action: "收藏/取消收藏最后一条自己发的口令"),
        KeyboardShortcutItem(id: "quote-last-reply", keys: "⌘⌥⇧Q", action: "引用最后一条 AI 回复"),
        KeyboardShortcutItem(id: "quote-last-prompt", keys: "⌘⌥Q", action: "引用最后一条自己发的口令"),
        KeyboardShortcutItem(id: "edit-last-prompt", keys: "⌘⌥L", action: "编辑最后一条自己发的口令"),
        KeyboardShortcutItem(id: "save-last-prompt-template", keys: "⌘⌥K", action: "把最后一条口令存为常用口令"),
        KeyboardShortcutItem(id: "export-conversation", keys: "⌘⇧X", action: "导出当前对话为 Markdown"),
        KeyboardShortcutItem(id: "export-conversation-pdf", keys: "⌘⌥⇧Y", action: "导出当前对话为 PDF"),
        KeyboardShortcutItem(id: "save-last-reply", keys: "⌘⌥X", action: "保存最后一条 AI 回复为文件"),
        KeyboardShortcutItem(id: "starred-only", keys: "⌘⌥⇧F", action: "只看收藏的消息"),
        KeyboardShortcutItem(id: "speaker-filter", keys: "⌘⌥⇧V", action: "切换发言人筛选"),
        KeyboardShortcutItem(id: "expand-long", keys: "⌘⌥⇧L", action: "展开/收起全部长消息"),
        KeyboardShortcutItem(id: "collapse-old-days", keys: "⌘⌥⇧D", action: "折起/展开全部旧日子"),
        KeyboardShortcutItem(id: "copy-conversation", keys: "⌘⌥⇧W", action: "复制当前对话全文"),
        KeyboardShortcutItem(id: "add-attachment", keys: "⌘⌥⇧B", action: "添加附件到输入框"),
        KeyboardShortcutItem(id: "composer-preview", keys: "⌘⌥V", action: "预览/编辑输入框 Markdown"),
        KeyboardShortcutItem(id: "clear-draft-attachments", keys: "⌘⌥⇧⌫", action: "移除全部草稿附件"),
        KeyboardShortcutItem(id: "clear-queue", keys: "⌘⌥⇧K", action: "清空排队消息"),
        KeyboardShortcutItem(id: "refresh-session", keys: "⌘⌥R", action: "刷新当前分支会话"),
        KeyboardShortcutItem(id: "pin-current", keys: "⌘⌥⇧T", action: "置顶/取消置顶当前分支"),
        KeyboardShortcutItem(id: "mark-all-read", keys: "⌘⌥⇧R", action: "本项目全部标为已读"),
        KeyboardShortcutItem(id: "duplicate-current", keys: "⌘⌥⇧N", action: "复制当前分支"),
        KeyboardShortcutItem(id: "archive-current", keys: "⌘⌥⇧A", action: "归档/恢复当前分支"),
        KeyboardShortcutItem(id: "role-settings", keys: "⌘⌥,", action: "打开当前分支设置"),
        KeyboardShortcutItem(id: "open-project-finder", keys: "⌘⌥⇧O", action: "在 Finder 中打开当前项目目录"),
        KeyboardShortcutItem(id: "open-project-terminal", keys: "⌘⌥T", action: "在终端中打开当前项目目录"),
        KeyboardShortcutItem(id: "move-project-up", keys: "⌘⌥⇧↑", action: "当前项目上移一位"),
        KeyboardShortcutItem(id: "move-project-down", keys: "⌘⌥⇧↓", action: "当前项目下移一位"),
        KeyboardShortcutItem(id: "project-settings", keys: "⌘⌥⇧,", action: "打开当前项目设置"),
        KeyboardShortcutItem(id: "export-project", keys: "⌘⌥⇧X", action: "导出整个项目为 Markdown"),
        KeyboardShortcutItem(id: "copy-project-directory", keys: "⌘⌥⇧P", action: "复制当前项目工作目录路径"),
        KeyboardShortcutItem(id: "copy-project-name", keys: "⌘⌥N", action: "复制当前项目名"),
        KeyboardShortcutItem(id: "copy-git-branch", keys: "⌘⌥G", action: "复制当前项目 Git 分支名"),
        KeyboardShortcutItem(id: "copy-project-markdown", keys: "⌘⌥W", action: "复制整个项目为 Markdown"),
        KeyboardShortcutItem(id: "copy-role-name", keys: "⌘⌥B", action: "复制当前分支名"),
        KeyboardShortcutItem(id: "copy-role-config", keys: "⌘⌥C", action: "复制当前分支配置"),
        KeyboardShortcutItem(id: "copy-role-session", keys: "⌘⌥S", action: "复制当前分支会话 ID"),
        KeyboardShortcutItem(id: "mark-current-unread", keys: "⌘⌥U", action: "把当前分支标为未读"),
        KeyboardShortcutItem(id: "jump-first-unread", keys: "⌘⌥J", action: "跳到第一条未读消息"),
        KeyboardShortcutItem(id: "export-backup", keys: "⌘⌥E", action: "导出数据备份"),
        KeyboardShortcutItem(id: "import-backup", keys: "⌘⌥O", action: "从备份恢复数据"),
        KeyboardShortcutItem(id: "toggle-handoff-tab", keys: "⌘⌥H", action: "切换交接面板待处理/记录"),
        KeyboardShortcutItem(id: "copy-project-note", keys: "⌘⌥P", action: "复制当前项目备注"),
        KeyboardShortcutItem(id: "copy-role-note", keys: "⌘⌥A", action: "复制当前分支备注"),
        KeyboardShortcutItem(id: "templates", keys: "⌘⇧L", action: "管理常用口令模板"),
        KeyboardShortcutItem(id: "model-settings", keys: "⌘,", action: "打开模型设置"),
        KeyboardShortcutItem(id: "shortcuts", keys: "⌘/", action: "打开快捷键一览"),
        KeyboardShortcutItem(id: "diagnostics", keys: "⌘⇧D", action: "打开诊断日志"),
        KeyboardShortcutItem(id: "cycle-appearance", keys: "⌘⌥D", action: "切换外观（跟随系统/浅色/深色）"),
        KeyboardShortcutItem(id: "copy", keys: "⌘C", action: "复制获得焦点的 AI 回复"),
        KeyboardShortcutItem(id: "escape", keys: "Esc", action: "关闭搜索或建议列表"),
        KeyboardShortcutItem(id: "next-model", keys: "⌘⌥M", action: "切换到下一个模型"),
        KeyboardShortcutItem(id: "prev-model", keys: "⌘⌥-", action: "切换到上一个模型"),
        KeyboardShortcutItem(id: "copy-role-model", keys: "⌘⇧B", action: "复制当前分支模型名"),
        KeyboardShortcutItem(id: "mark-current-read", keys: "⌘⌥⇧I", action: "把当前分支标为已读"),
        KeyboardShortcutItem(id: "copy-current-draft", keys: "⌘⌥⇧G", action: "复制当前分支草稿"),
        KeyboardShortcutItem(id: "export-handoff-records", keys: "⌘⇧O", action: "导出全部交接记录"),
        KeyboardShortcutItem(id: "clear-current-conversation", keys: "⌘⌥⇧Z", action: "清空当前对话"),
        KeyboardShortcutItem(id: "toggle-turn-notifications", keys: "⌘⇧I", action: "切换轮次完成通知"),
        KeyboardShortcutItem(id: "toggle-failure-only-notifications", keys: "⌘⇧Q", action: "切换只在失败时发通知"),
        KeyboardShortcutItem(id: "export-conversation-html", keys: "⌘⇧W", action: "导出当前对话为 HTML"),
        KeyboardShortcutItem(id: "export-conversation-plain-text", keys: "⌘⇧V", action: "导出当前对话为纯文本"),
        KeyboardShortcutItem(id: "delete-current-role", keys: "⌘⇧⌫", action: "删除当前分支"),
        KeyboardShortcutItem(id: "export-conversation-json", keys: "⌘⇧K", action: "导出当前对话为 JSON"),
        KeyboardShortcutItem(id: "delete-current-project", keys: "⌘⌥⌫", action: "删除当前项目"),
        KeyboardShortcutItem(id: "save-current-draft-template", keys: "⌘⇧G", action: "把当前草稿存为常用口令"),
        KeyboardShortcutItem(id: "mark-all-projects-read", keys: "⌘⇧Y", action: "全部项目全部标为已读"),
        KeyboardShortcutItem(id: "move-role-up", keys: "⌘⇧↑", action: "当前分支上移一位"),
        KeyboardShortcutItem(id: "move-role-down", keys: "⌘⇧↓", action: "当前分支下移一位"),
        KeyboardShortcutItem(id: "clear-finished-cards", keys: "⌘⌥Z", action: "清理当前项目已完成的交接卡"),
        KeyboardShortcutItem(id: "clear-turn-history", keys: "⌘⇧0", action: "清空当前分支轮次记录"),
        KeyboardShortcutItem(id: "session-picker", keys: "⌘⌥/", action: "选择当前分支已有会话"),
        KeyboardShortcutItem(id: "copy-queued", keys: "⌘⌥;", action: "复制全部排队消息"),
        KeyboardShortcutItem(id: "prev-day", keys: "⌘⇧[", action: "跳到上一天的消息"),
        KeyboardShortcutItem(id: "next-day", keys: "⌘⇧]", action: "跳到下一天的消息"),
        KeyboardShortcutItem(id: "copy-role-overview", keys: "⌘⌥'", action: "复制当前分支对话概览"),
        KeyboardShortcutItem(id: "reset-pane-widths", keys: "⌘⌥=", action: "重置侧边栏与交接面板宽度"),
        KeyboardShortcutItem(id: "unbind-session", keys: "⌘⌥\\", action: "解除当前分支会话绑定"),
        KeyboardShortcutItem(id: "export-role-config", keys: "⌘⌥`", action: "导出当前分支配置为文件"),
        KeyboardShortcutItem(id: "copy-project-overview", keys: "⌘⇧Z", action: "复制当前项目概览"),
        KeyboardShortcutItem(id: "next-running", keys: "⌘⌥]", action: "跳到下一个正在执行的分支"),
        KeyboardShortcutItem(id: "prev-running", keys: "⌘⌥[", action: "跳到上一个正在执行的分支"),
        KeyboardShortcutItem(id: "clear-current-draft", keys: "⌘⌥⇧;", action: "清空当前草稿"),
        KeyboardShortcutItem(id: "copy-project-pending", keys: "⌘⇧'", action: "复制本项目待确认清单"),
        KeyboardShortcutItem(id: "review-project-pending", keys: "⌘⌥⇧]", action: "审本项目下一张待确认卡"),
        KeyboardShortcutItem(id: "next-draft", keys: "⌘⇧.", action: "跳到下一个有草稿的分支"),
        KeyboardShortcutItem(id: "prev-draft", keys: "⌘⇧,", action: "跳到上一个有草稿的分支"),
        KeyboardShortcutItem(id: "copy-all-pending", keys: "⌘⌥⇧'", action: "复制全部项目待确认清单"),
        KeyboardShortcutItem(id: "next-cancelled", keys: "⌘⇧=", action: "跳到下一条已中止的消息"),
        KeyboardShortcutItem(id: "prev-cancelled", keys: "⌘⇧-", action: "跳到上一条已中止的消息"),
        KeyboardShortcutItem(id: "copy-turn-stats", keys: "⌘⌥⇧=", action: "复制当前分支轮次耗时"),
        KeyboardShortcutItem(id: "copy-recent-turns", keys: "⌘⌥⇧-", action: "复制全部最近轮次记录"),
        KeyboardShortcutItem(id: "copy-all-starred", keys: "⌘⇧;", action: "复制全部收藏清单"),
        KeyboardShortcutItem(id: "copy-role-attachments", keys: "⌘⇧\\", action: "复制当前分支附件清单"),
        KeyboardShortcutItem(id: "copy-handoff-records", keys: "⌘⌥⇧[", action: "复制当前项目交接记录"),
        KeyboardShortcutItem(id: "copy-diagnostics", keys: "⌘⌥⇧\\", action: "复制全部诊断日志"),
        KeyboardShortcutItem(id: "copy-role-prompt", keys: "⌘⌥⇧`", action: "复制当前分支角色提示词"),
        KeyboardShortcutItem(id: "next-pending-role", keys: "⌘⌥⇧→", action: "跳到下一个有待确认卡的分支"),
        KeyboardShortcutItem(id: "prev-pending-role", keys: "⌘⌥⇧←", action: "跳到上一个有待确认卡的分支"),
        KeyboardShortcutItem(id: "export-all-starred", keys: "⌘⇧`", action: "导出全部收藏为 Markdown 文件"),
        KeyboardShortcutItem(id: "export-all-pending", keys: "⌘⌥⇧0", action: "导出全部项目待确认清单为 Markdown 文件"),
        KeyboardShortcutItem(id: "copy-all-templates", keys: "⌘⌥⇧.", action: "复制全部口令模板清单"),
        KeyboardShortcutItem(id: "copy-shortcuts", keys: "⌘⌥⇧/", action: "复制快捷键一览"),
        KeyboardShortcutItem(id: "next-awaiting-role", keys: "⌘⇧→", action: "跳到下一个等待回传的分支"),
        KeyboardShortcutItem(id: "prev-awaiting-role", keys: "⌘⇧←", action: "跳到上一个等待回传的分支"),
        KeyboardShortcutItem(id: "export-diagnostics", keys: "⌘⌥⇧1", action: "导出全部诊断日志为 Markdown 文件"),
        KeyboardShortcutItem(id: "export-project-pending", keys: "⌘⌥⇧2", action: "导出本项目待确认清单为 Markdown 文件"),
        KeyboardShortcutItem(id: "copy-all-projects-overview", keys: "⌘⌥⇧3", action: "复制全部项目概览"),
        KeyboardShortcutItem(id: "export-role-attachments", keys: "⌘⌥⇧4", action: "导出当前分支附件清单为 Markdown 文件"),
        KeyboardShortcutItem(id: "copy-project-starred", keys: "⌘⌥⇧5", action: "复制本项目收藏清单"),
        KeyboardShortcutItem(id: "export-project-starred", keys: "⌘⌥⇧6", action: "导出本项目收藏清单为 Markdown 文件"),
        KeyboardShortcutItem(id: "copy-role-starred", keys: "⌘⌥⇧7", action: "复制当前分支收藏清单"),
        KeyboardShortcutItem(id: "export-all-templates", keys: "⌘⌥⇧8", action: "导出全部口令模板清单为 Markdown 文件"),
        KeyboardShortcutItem(id: "export-shortcuts", keys: "⌘⌥⇧9", action: "导出快捷键一览为 Markdown 文件"),
    ]

    /// 按按键或动作筛（Raycast 命令面板的搜索思路）：快捷键攒到二十多条，
    /// 想查“停止是哪个键”时敲“停止”比一页页扫快；空查询返回全部，
    /// 不区分大小写（敲 esc 也能找到 Esc）。
    static func filter(query: String) -> [KeyboardShortcutItem] {
        let needle = query.trimmed.lowercased()
        guard !needle.isEmpty else { return all }
        return all.filter {
            $0.keys.lowercased().contains(needle) || $0.action.lowercased().contains(needle)
        }
    }

    /// 单条快捷键的纯文本（Raycast 命令面板复制清单的思路）：
    /// 只想把某一个键贴进笔记时右键复制这一条，不用复制整份
    /// 再删；和整份表同一口径。
    static func line(item: KeyboardShortcutItem) -> String {
        "\(item.keys) — \(item.action)"
    }

    /// 整份快捷键表写成纯文本（Raycast 命令面板复制清单的思路）：
    /// 贴进笔记或发给同事时不用对着一览一条一条抄；筛着的时候只复制
    /// 筛出来的这几条，和屏幕上看到的一致。
    static func text(items: [KeyboardShortcutItem]) -> String {
        (["DevRelay 快捷键一览"] + items.map { line(item: $0) })
            .joined(separator: "\n")
    }
}
