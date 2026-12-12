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

    /// 把排队的一条往前或往后挪一位（Slack / Telegram 排队消息调序的
    /// 思路）：排了好几条才发现最要紧的那句排在最后，不用撤回重发、
    /// 也不用等前面几条跑完，挪到前面先发。挪出队列范围时原样返回，
    /// 不报错也不丢消息。
    static func moved(_ queue: [QueuedMessage], from index: Int, by offset: Int) -> [QueuedMessage] {
        let target = index + offset
        guard queue.indices.contains(index), queue.indices.contains(target) else { return queue }
        var next = queue
        next.swapAt(index, target)
        return next
    }

    /// 能不能把排队的消息填回输入框改（Slack / Telegram 排队消息可编辑的
    /// 思路）：排队时发现口令写错了，不用撤回再整条重敲，填回去改几个字
    /// 再发。只有纯文本能填：带附件、带 @ 交接目标或带引用 id 的填回去
    /// 会把那些东西丢掉，和“编辑后重新发送”只对纯文本开是同一条线，
    /// 那些只给撤回。返回可填的文本，不能填返回 nil。
    static func editableText(of message: QueuedMessage) -> String? {
        guard message.files.isEmpty, message.handoffTargets.isEmpty,
              message.quoteID == nil, !message.text.trimmed.isEmpty else { return nil }
        return message.text
    }

    /// 全部排队消息的文本：一行一条、按发送顺序，纯附件消息写“附件消息”
    /// 占位，和排队条里每行显示的口径一致。排队条标题右键复制全部时用它，
    /// 攒的几句口令想先贴到别处核对不用逐条抄；一条文本都没有时为空串，
    /// 调用方不给复制入口。
    static func text(of queue: [QueuedMessage]) -> String {
        guard queue.contains(where: { !$0.text.isEmpty }) else { return "" }
        return queue.map { $0.text.isEmpty ? "附件消息" : $0.text }.joined(separator: "\n")
    }
}
