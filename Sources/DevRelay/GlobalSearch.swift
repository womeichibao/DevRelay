import Foundation

/// 全局搜索（Slack 的全局搜索思路）：⌘F 只在当前对话里找，记得一句话、
//  不记得在哪个分支时就得一个个点开翻；全局搜索在整个项目里找，
//  点一下结果就跳到那个分支的那条消息。匹配逻辑是纯函数，方便测试。
enum GlobalSearch {
    struct Hit: Identifiable, Sendable {
        let roleID: UUID
        let roleName: String
        let message: RelayMessage

        var id: UUID { message.id }
    }

    /// 按项目里的分支顺序、分支内按消息顺序返回命中。query 为空时返回空数组；
    /// 已归档的分支不搜，归档就是不想再被翻出来。
    static func search(in project: RelayProject, query: String) -> [Hit] {
        let needle = query.trimmed.lowercased()
        guard !needle.isEmpty else { return [] }
        var hits: [Hit] = []
        for role in project.roles where !role.archived {
            for message in role.messages where searchableText(message).lowercased().contains(needle) {
                hits.append(Hit(roleID: role.id, roleName: role.name, message: message))
            }
        }
        return hits
    }

    /// 可搜的正文：用户消息存的是带 “[DevRelay 角色]” 前缀的完整口令，
//  搜的时候只搜 “[本轮请求]” 后面的真正请求，别让前缀里的角色名误命中。
    static func searchableText(_ message: RelayMessage) -> String {
        if message.isUser, message.text.hasPrefix("[DevRelay 角色]"),
           let request = message.text.range(of: "\n[本轮请求]\n") {
            return String(message.text[request.upperBound...])
        }
        return message.text
    }

    /// 摘要：命中处前后各留一点上下文，太长截断，首尾补省略号；
//  换行压成空格，一行放得下。
    static func snippet(for message: RelayMessage, query: String, radius: Int = 40) -> String {
        let body = searchableText(message)
        let needle = query.trimmed.lowercased()
        guard let range = body.lowercased().range(of: needle) else { return body.capped(120) }
        let start = body.index(range.lowerBound, offsetBy: -radius, limitedBy: body.startIndex) ?? body.startIndex
        let end = body.index(range.upperBound, offsetBy: radius, limitedBy: body.endIndex) ?? body.endIndex
        var snippet = String(body[start..<end])
        if start > body.startIndex { snippet = "…" + snippet }
        if end < body.endIndex { snippet += "…" }
        return snippet.replacingOccurrences(of: "\n", with: " ")
    }
}
