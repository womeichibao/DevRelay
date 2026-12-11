import Foundation

/// 排队发送（ChatGPT / Slack 的思路）：轮次执行中还能继续写下一条，
/// 发出去的消息先排队，等本轮结束自动接着发，不用等在原地干瞪眼。
/// 只记内存，不进磁盘；重启后排队的消息就没了，轮次结束才真正发出去。
struct QueuedMessage {
    var text: String
    var files: [RelayInputFile]
    var handoffTargets: [RelayRole]
    var handoffAttachments: [RelayAttachment]? = nil
    var quoteID: UUID? = nil
    var onDelivery: ((Bool) -> Void)? = nil
}

/// 排队本身的纯逻辑：先进先出，最多排 5 条，满了就不再收，
/// 免得一轮没跑完、队列越攒越长。方便测试。
enum SendQueue {
    static let maximumQueued = 5

    static func enqueue(_ message: QueuedMessage, into queue: [QueuedMessage]) -> [QueuedMessage]? {
        guard queue.count < maximumQueued else { return nil }
        return queue + [message]
    }

    static func dequeue(from queue: [QueuedMessage]) -> (QueuedMessage, [QueuedMessage])? {
        guard let first = queue.first else { return nil }
        return (first, Array(queue.dropFirst()))
    }
}
