import AppKit
import CoreGraphics
import CoreText

/// 对话导出 PDF（ChatGPT 桌面端“分享对话”的思路）：Markdown 导出适合再编辑，
/// 发给别人看、归档留底时 PDF 更方便——不用装应用也能打开，版式也固定。
/// 用 Core Text 分页排版：A4、标题大一号、正文系统字体、每页底写页码。
/// 纯函数，方便测试；写文件由界面层用 NSSavePanel 做。
enum ConversationPDF {
    static let pageSize = CGSize(width: 595.2, height: 841.8)
    static let margin: CGFloat = 48

    /// 生成一整份对话的 PDF 数据。标题或正文都空时返回 nil；
    /// 排版器一页排不下任何字时停下，避免空转死循环。
    static func data(markdown: String, title: String) -> Data? {
        let body = markdown.trimmed
        let full = title.trimmed.isEmpty ? body : title + "\n\n" + body
        guard !full.isEmpty else { return nil }
        let attributed = NSMutableAttributedString(string: full, attributes: [
            .font: NSFont.systemFont(ofSize: 12),
            .foregroundColor: NSColor.textColor,
        ])
        if !title.trimmed.isEmpty {
            attributed.addAttribute(.font, value: NSFont.boldSystemFont(ofSize: 18),
                                    range: NSRange(location: 0, length: title.utf16.count))
        }
        let framesetter = CTFramesetterCreateWithAttributedString(attributed as CFAttributedString)
        let output = NSMutableData()
        guard let consumer = CGDataConsumer(data: output as CFMutableData) else { return nil }
        var pageRect = CGRect(origin: .zero, size: pageSize)
        guard let context = CGContext(consumer: consumer, mediaBox: &pageRect, nil) else { return nil }
        let contentRect = CGRect(x: margin, y: margin + 20,
                                 width: pageSize.width - margin * 2,
                                 height: pageSize.height - margin * 2 - 20)
        var offset = 0
        var page = 0
        while offset < attributed.length {
            let path = CGPath(rect: contentRect, transform: nil)
            let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: offset, length: 0), path, nil)
            let visible = CTFrameGetVisibleStringRange(frame)
            guard visible.length > 0 else { break }
            context.beginPage(mediaBox: &pageRect)
            CTFrameDraw(frame, context)
            drawFooter(page: page + 1, in: context)
            context.endPage()
            offset += visible.length
            page += 1
        }
        guard page > 0 else { return nil }
        context.closePDF()
        return output as Data
    }

    /// 页脚页码：居中写在下边距里，和正文用同一套 Core Text 画，
    /// 不走 AppKit 的字符串绘制，免得在 PDF 坐标系里画反。
    private static func drawFooter(page: Int, in context: CGContext) {
        let text = NSAttributedString(string: "第 \(page) 页", attributes: [
            .font: NSFont.systemFont(ofSize: 10),
            .foregroundColor: NSColor.secondaryLabelColor,
        ])
        let line = CTLineCreateWithAttributedString(text as CFAttributedString)
        let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        context.textPosition = CGPoint(x: (pageSize.width - width) / 2, y: margin - 14)
        CTLineDraw(line, context)
    }
}
