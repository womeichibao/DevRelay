import AppKit
import SwiftUI

struct MarkdownMessageView: View, Equatable {
    let source: String
    var inverted = false

    var body: some View {
        MarkdownBlocks(blocks: MessageMarkdown.parse(source), inverted: inverted)
            .textSelection(.enabled)
            .environment(\.openURL, OpenURLAction { url in
                MessageMarkdown.webLink(url) == nil ? .discarded : .systemAction
            })
            .contextMenu {
                Button("复制原文") {
                    copyMessageText(source)
                }
            }
    }
}

struct CopyReplyButton: View {
    let source: String
    // 默认不显示，鼠标移到本条回复上才显示；不带文字，只留图标。
    var visible = true
    @State private var copyCount = 0
    @State private var copied = false

    var body: some View {
        // 复制两种格式（ChatGPT 桌面端的思路）：Markdown 原文照搬到别处会带标记，
        // 纯文本去掉了加粗、链接这些格式，粘到别处不用再清。
        Menu {
            Button("复制 Markdown") { copy(source) }
            Button("复制纯文本") { copy(MessageCopy.plainText(from: source)) }
        } label: {
            Label(copied ? "已复制回复" : "复制回复", systemImage: copied ? "checkmark" : "doc.on.doc")
                .labelStyle(.iconOnly)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(copied ? RelayPalette.sent : RelayPalette.muted)
                .frame(width: 24, height: 24, alignment: .center)
                .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .opacity(visible ? 1 : 0)
        .disabled(!visible)
        .accessibilityLabel(copied ? "已复制回复" : "复制回复")
        .help("复制整条回复：Markdown 原文或去格式的纯文本")
        .task(id: copyCount) {
            guard copied, (try? await Task.sleep(for: .seconds(2))) != nil, !Task.isCancelled else { return }
            copied = false
        }
    }

    private func copy(_ text: String) {
        copied = copyMessageText(text)
        if copied { copyCount += 1 }
    }
}

@MainActor @discardableResult
func copyMessageText(_ source: String) -> Bool {
    let clipboard = NSPasteboard.general
    clipboard.clearContents()
    return clipboard.setString(source, forType: .string)
}

/// 代码块（ChatGPT / GitHub 的思路）：AI 贴了一段代码，不用全选再复制，
/// 右上角点一下整段进剪贴板；语言名还在左上角，复制后变“已复制”两秒。
private struct CodeBlockView: View {
    let block: MessageMarkdown.Block
    let language: String?
    let inverted: Bool
    @State private var copied = false
    @State private var copyCount = 0

    private var foreground: Color { inverted ? RelayPalette.paper : RelayPalette.ink }
    private var surface: Color { inverted ? foreground.opacity(0.12) : RelayPalette.pane }
    private var border: Color { inverted ? foreground.opacity(0.24) : RelayPalette.line }

    private var source: String {
        let raw = String(block.text.characters)
        return raw.last == "\n" ? String(raw.dropLast()) : raw
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                if let name = language?.split(whereSeparator: \.isWhitespace).first {
                    Text(name)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(inverted ? foreground : RelayPalette.muted)
                }
                Spacer(minLength: 0)
                Button { copy() } label: {
                    Label(copied ? "已复制" : "复制代码",
                          systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.plain)
                .foregroundStyle(copied ? RelayPalette.sent : (inverted ? foreground : RelayPalette.muted))
                .help("复制整段代码")
                .accessibilityLabel(copied ? "已复制代码" : "复制代码")
                .task(id: copyCount) {
                    guard copied, (try? await Task.sleep(for: .seconds(2))) != nil, !Task.isCancelled else { return }
                    copied = false
                }
                // 保存为文件（VS Code / GitHub 的思路）：AI 给的代码不只想看，
                // 还想直接拿去跑；复制了还得自己新建文件挑后缀，这里一步存成文件，
                // 后缀按语言栏里的语言定，不认识的语言存成 .txt。
                Button { save() } label: {
                    Label("保存为文件", systemImage: "square.and.arrow.down")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.plain)
                .foregroundStyle(inverted ? foreground : RelayPalette.muted)
                .help("把这段代码保存成文件")
                .accessibilityLabel("保存代码为文件")
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            Rectangle().fill(border).frame(height: 1)
            ScrollView(.horizontal) {
                Text(verbatim: source)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(foreground)
                    .lineSpacing(3)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(11)
            }
        }
        .background(surface, in: RoundedRectangle(cornerRadius: 9))
        .overlay { RoundedRectangle(cornerRadius: 9).strokeBorder(border).allowsHitTesting(false) }
    }

    private func copy() {
        copied = copyMessageText(source)
        if copied { copyCount += 1 }
    }

    private func save() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = CodeBlockFile.suggestedFilename(language: language)
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? source.write(to: url, atomically: true, encoding: .utf8)
    }
}

private struct MarkdownBlocks: View {
    let blocks: [MessageMarkdown.Block]
    let inverted: Bool
    var spacing: CGFloat = 8

    private var foreground: Color { inverted ? RelayPalette.paper : RelayPalette.ink }
    private var surface: Color { inverted ? foreground.opacity(0.12) : RelayPalette.pane }
    private var border: Color { inverted ? foreground.opacity(0.24) : RelayPalette.line }

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(blocks) { block in content(for: block) }
        }
    }

    @ViewBuilder
    private func content(for block: MessageMarkdown.Block) -> some View {
        switch block.kind {
        case .header(let level):
            let size: CGFloat = level == 1 ? 22 : level == 2 ? 18 : 15
            inlineText(block.text, size: size, weight: .semibold)
                .accessibilityAddTraits(.isHeader)
        case .unorderedList:
            list(block, ordered: false)
        case .orderedList:
            list(block, ordered: true)
        case .blockQuote:
            HStack(alignment: .top, spacing: 10) {
                MarkdownBlocks(blocks: block.children, inverted: inverted)
            }
            .padding(.leading, 12)
            .background(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(border)
                    .frame(width: 3)
            }
        case .codeBlock(let language):
            CodeBlockView(block: block, language: language, inverted: inverted)
        case .table(let columns):
            table(block, columns: columns)
        case .thematicBreak:
            Rectangle()
                .fill(border)
                .frame(height: 1)
                .padding(.vertical, 3)
                .accessibilityHidden(true)
        default:
            if block.children.isEmpty {
                inlineText(block.text)
            } else {
                MarkdownBlocks(blocks: block.children, inverted: inverted)
            }
        }
    }

    private func inlineText(_ text: AttributedString, size: CGFloat = 14,
                            weight: Font.Weight = .regular) -> some View {
        var styled = text
        for run in text.runs {
            if run.inlinePresentationIntent?.contains(.code) == true {
                styled[run.range].font = .system(size: size - 1, weight: weight, design: .monospaced)
            }
            if let target = run.link ?? run.imageURL {
                styled[run.range].imageURL = nil
                let link = MessageMarkdown.webLink(target)
                styled[run.range].link = link
                if link != nil {
                    styled[run.range].foregroundColor = inverted ? foreground : RelayPalette.accent
                    styled[run.range].underlineStyle = .single
                }
            }
        }
        return Text(styled)
            .font(.system(size: size, weight: weight))
            .foregroundStyle(foreground)
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func list(_ block: MessageMarkdown.Block, ordered: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            ForEach(block.children) { item in
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    if let isCompleted = item.taskCompleted {
                        Image(systemName: isCompleted ? "checkmark.square.fill" : "square")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(isCompleted && !inverted ? RelayPalette.sent : foreground)
                            .frame(minWidth: 16)
                            .accessibilityLabel(isCompleted ? "已完成" : "待完成")
                    } else if case .listItem(let ordinal) = item.kind {
                        Text(ordered ? "\(ordinal)." : "•")
                            .font(.system(size: 14).monospacedDigit())
                            .foregroundStyle(foreground)
                            .frame(minWidth: 16, alignment: .trailing)
                    }
                    MarkdownBlocks(blocks: item.children, inverted: inverted, spacing: 5)
                }
            }
        }
    }

    private func table(_ block: MessageMarkdown.Block, columns: [PresentationIntent.TableColumn]) -> some View {
        let rows = block.children.map(TableRow.init)
        let widths = columns.indices.map { index in
            let length = rows.compactMap { $0.cells[index]?.characters.count }.max() ?? 0
            return CGFloat(min(240, max(92, 22 + min(30, length) * 8)))
        }
        return ScrollView(.horizontal) {
            Grid(alignment: .topLeading, horizontalSpacing: 0, verticalSpacing: 0) {
                ForEach(rows) { row in
                    GridRow {
                        ForEach(columns.indices, id: \.self) { index in
                            let alignment: Alignment = switch columns[index].alignment {
                            case .center: .top
                            case .right: .topTrailing
                            default: .topLeading
                            }
                            inlineText(row.cells[index] ?? AttributedString(), size: 13,
                                       weight: row.header ? .semibold : .regular)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .frame(width: widths[index], alignment: alignment)
                        }
                    }
                    .background(row.header ? surface : .clear)
                    if row.id != rows.last?.id {
                        Rectangle().fill(border).frame(height: 1).gridCellUnsizedAxes(.horizontal)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(border).allowsHitTesting(false) }
        }
    }

    private struct TableRow: Identifiable {
        let id: Int
        let header: Bool
        let cells: [Int: AttributedString]

        init(_ row: MessageMarkdown.Block) {
            id = row.id
            header = row.kind == .tableHeaderRow
            cells = Dictionary(uniqueKeysWithValues: row.children.compactMap { cell in
                guard case .tableCell(let column) = cell.kind else { return nil }
                return (column, cell.text)
            })
        }
    }
}
