import Foundation

/// 各家服务真实返回格式的样本数据：解析改动先跑这些样本测试，而不是只靠手写的小例子。
///
/// 来源：Claude Code `--print --output-format stream-json`、自配模型 Chat Completions SSE、
/// Codex App Server `thread/turns/list`（`itemsView=full`）。
/// 样本里故意留了未知类型、缺字段、content 是字符串等边界情况，解析必须跳过它们而不报错、
/// 不编造工具名；样本本身不含任何密钥或真实项目路径。
enum AdapterSamples {
    /// Claude stream-json：含未知事件类型、content 是纯字符串的 assistant 消息、
    /// 缺 name 的 tool_use、坏掉的一行 JSON。
    static let claudeStreamJSON: Data = """
        {"type":"system","subtype":"init","session_id":"00000000-0000-0000-0000-000000000000"}
        {"type":"assistant","message":{"id":"msg-1","content":"先看登录代码。"}}
        {"type":"assistant","message":{"id":"msg-1","content":[{"type":"text","text":"先看登录代码，再跑测试。"},{"type":"tool_use","id":"toolu-1","name":"Read","input":{"file_path":"src/login.ts"}},{"type":"tool_use","id":"toolu-2","input":{"command":"npm test"}},{"type":"thinking","text":"想想"}}]}}
        {"type":"compact_boundary","message":{"id":"msg-x"}}
        {"type":"assistant","message":{"id":"msg-2","content":[{"type":"text","text":"测试通过。"}]}}
        {not json
        {"type":"result","result":"测试通过。","session_id":"00000000-0000-0000-0000-000000000000"}
        """.data(using: .utf8) ?? Data()

    /// 自配模型 SSE 行：含未知字段、缺 content 的块、坏掉的 JSON、非 data 行。
    static let compatibleSSELines: [String] = [
        "data: {\"choices\":[{\"delta\":{\"content\":\"今天\",\"role\":\"assistant\",\"extra\":\"ignored\"}}]}",
        "data: {\"choices\":[{\"delta\":{\"tool_calls\":[{\"index\":0,\"function\":{\"name\":\"get_weather\"}}]}}]}",
        "data: {\"choices\":[{\"delta\":{}}]}",
        "data: {broken json",
        ": ping",
        "data: [DONE]",
    ]

    /// Codex thread/turns/list 的轮次：API 按时间倒序返回（sortDirection=desc），
    /// 解析后要按时间正序输出。userMessage 的 content 有数组和字符串两种形态，
    /// 含未知 item 类型、缺 id 的记录、空文本的 agentMessage。
    static var codexTurns: [[String: Any]] { [
        ["id": "turn-2", "items": [
            ["id": "item-u2", "type": "userMessage", "content": "重复"],
            ["type": "agentMessage", "text": "同", "phase": "final_answer"],
            ["id": "item-a3", "type": "agentMessage", "text": "   "],
        ]],
        ["id": "turn-1", "items": [
            ["id": "item-u1", "type": "userMessage",
             "content": [["type": "text", "text": "重复"]]],
            ["id": "item-a1", "type": "agentMessage", "text": "同", "phase": "final_answer"],
            ["id": "item-x1", "type": "futureItem", "text": "以后才有的类型"],
        ]],
    ] }
}
