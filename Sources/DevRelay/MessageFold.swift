import Foundation

/// 长消息折叠（Slack / ChatGPT 的长消息收起思路）：对话里翻到很长的一条回复时，
/// 不用一屏一屏往下翻，先看个开头，需要再展开全文。纯函数，方便测试。
enum MessageFold {
    /// 超过这个字数才折叠：短消息不折，免得每条都多个按钮。
    static let threshold = 1200

    static func needsFold(_ text: String) -> Bool { text.count > threshold }

    /// 一组正文里有没有需要折叠的长消息：没有时“展开全部长消息”不用给入口。
    static func anyNeedsFold(_ texts: [String]) -> Bool { texts.contains(where: needsFold) }

    /// 折叠时显示的前半部分：优先在段落边界断开，Markdown 不会被拦腰截断；
    /// 没有合适断点时硬切。预览里被截断的代码块要补一个结束标记，否则渲染会乱。
    static func preview(_ text: String) -> String {
        guard needsFold(text) else { return text }
        let cutIndex = text.index(text.startIndex, offsetBy: threshold)
        let head = String(text[..<cutIndex])
        // 优先在最后一个空行处断开：段落完整，代码块和列表都不断在中间。
        // 断点太靠前（开头不到 400 字）时不值得折段落，直接硬切。
        if let paragraphBreak = head.range(of: "\n\n", options: .backwards),
           head.distance(from: head.startIndex, to: paragraphBreak.lowerBound) > 400 {
            return closeCodeFence(String(head[..<paragraphBreak.lowerBound]))
        }
        return closeCodeFence(head)
    }

    private static func closeCodeFence(_ text: String) -> String {
        // 代码围栏不成对时补一个结束标记，否则预览里的代码块会吞掉后面的内容。
        let fences = text.components(separatedBy: "```").count - 1
        return fences % 2 == 1 ? text + "\n```" : text
    }
}
