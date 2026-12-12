import AppKit
import ImageIO
import SwiftUI

struct SentAttachmentStrip: View {
    let attachments: [RelayAttachment]
    let store: RelayStore
    // 正在预览大图的已发图片：草稿图片点开能看大图，已发的之前只能外部打开，
    // 现在点一下也在应用里看大图；非图片附件仍是外部打开。
    @State private var previewID: UUID?

    var body: some View {
        if !attachments.isEmpty {
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(attachments) { attachment in
                        let url = store.attachmentURL(attachment)
                        Group {
                            if attachment.isImage {
                                Button { previewID = attachment.id } label: {
                                    AttachmentLabel(attachment: attachment, url: url)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 5)
                                        .background(RelayPalette.pane, in: RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                                .help("预览 \(attachment.name)")
                                .popover(isPresented: Binding(
                                    get: { previewID == attachment.id },
                                    set: { if !$0, previewID == attachment.id { previewID = nil } }
                                )) {
                                    if let url, let image = NSImage(contentsOf: url) {
                                        VStack(spacing: 8) {
                                            Image(nsImage: image)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 420, height: 290)
                                            // 标题行：点开大图只看画面不知道是哪个文件，
                                            // 名字和大小写在下面，同名文件也分得清。
                                            Text(AttachmentSize.previewCaption(name: attachment.name,
                                                                             size: attachment.size))
                                                .font(.system(size: 11, weight: .medium))
                                                .foregroundStyle(RelayPalette.muted)
                                                .lineLimit(1)
                                                .truncationMode(.middle)
                                            // 复制图片（Slack / Telegram 的思路）：AI 返回的截图、
                                            // 流程图想贴到别处时，不用先存到磁盘再找文件，直接进剪贴板。
                                            // 另存为（Preview 的思路）：要把原图留一份到自己的
                                            // 文件夹时，不用先去 Finder 里翻附件目录。
                                            HStack(spacing: 8) {
                                                Button("复制图片") { copyImage(image) }
                                                    .buttonStyle(.bordered)
                                                    .controlSize(.small)
                                                    .help("把这张图片复制到剪贴板")
                                                    .accessibilityLabel("复制图片")
                                                Button("另存为…") { saveAttachment(attachment, from: url) }
                                                    .buttonStyle(.bordered)
                                                    .controlSize(.small)
                                                    .help("把这张图片的原文件存到别处")
                                                    .accessibilityLabel("另存为")
                                            }
                                        }
                                        .padding(10)
                                        .accessibilityLabel(attachment.name)
                                    } else {
                                        Text("无法预览此图片。").padding(14)
                                    }
                                }
                            } else {
                                Button {
                                    guard let url, NSWorkspace.shared.open(url) else {
                                        store.errorMessage = "无法打开附件「\(attachment.name)」。"
                                        return
                                    }
                                } label: {
                                    AttachmentLabel(attachment: attachment, url: url)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 5)
                                        .background(RelayPalette.pane, in: RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                                .help("打开 \(attachment.name)")
                            }
                        }
                        // 在 Finder 中显示（和附件一览同款右键）：已发附件在磁盘上的
                        // 原文件要改名、压缩或发给别人时，不用先猜它存在哪个目录。
                        .contextMenu {
                            // 复制文件名（Finder 复制名称的思路，和附件
                            // 一览、全局搜索附件行同一条线）：口令里要
                            // 引用这个文件名时右键直接抄，不用对着名字
                            // 一个字一个字敲；原文件不在了名字也照样能抄。
                            Button("复制文件名") { _ = copyMessageText(attachment.name) }
                            if attachment.isImage, let url, let image = NSImage(contentsOf: url) {
                                Button("复制图片") { copyImage(image) }
                            }
                            if let url {
                                // 复制文件和另存为（Finder 的思路，和附件
                                // 一览、全局搜索附件行同一条线）：已发附件
                                // 条以前只有图片能另存、非图片只能去
                                // Finder 里找，日志、PDF 这类文件想粘到
                                // 别处或留一份到自己的文件夹，右键直接
                                // 带走，不用先跳附件一览。
                                Button("复制文件") {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.writeObjects([url as NSURL])
                                }
                                Button("另存为…") { saveAttachment(attachment, from: url) }
                                Button("在 Finder 中显示") {
                                    NSWorkspace.shared.activateFileViewerSelecting([url])
                                }
                            }
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    private func copyImage(_ image: NSImage) {
        let board = NSPasteboard.general
        board.clearContents()
        board.writeObjects([image])
    }

    /// 另存为：把附件原文件拷到用户选的位置，默认文件名就是附件名；
    /// 目标已存在时先删掉再拷（保存面板已经问过是否覆盖）。
    private func saveAttachment(_ attachment: RelayAttachment, from url: URL) {
        AttachmentSave.save(attachment, from: url) { store.errorMessage = $0 }
    }
}

/// 附件另存为（Preview / Finder 的思路）：已发附件条、附件一览和
/// 全局搜索附件结果共用同一份保存逻辑，默认文件名就是附件名，
/// 目标已存在时先删掉再拷（保存面板已经问过是否覆盖），失败时
/// 把原因交回调用方报错，不静默吞掉。
enum AttachmentSave {
    static func save(_ attachment: RelayAttachment, from url: URL,
                     onError: (String) -> Void) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = attachment.name
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let destination = panel.url else { return }
        do {
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: url, to: destination)
        } catch {
            onError("另存为失败：\(error.localizedDescription)")
        }
    }
}

struct DraftAttachmentStrip: View {
    let drafts: [AttachmentDraft]
    let remove: (UUID) -> Void
    /// 全部移除：调用方不传时不显示，只在输入框的草稿条上用。
    var removeAll: (() -> Void)? = nil
    @State private var previewID: UUID?

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 7) {
                ForEach(drafts) { draft in
                    HStack(spacing: 4) {
                        if draft.attachment.isImage {
                            Button { previewID = draft.id } label: {
                                AttachmentLabel(attachment: draft.attachment, data: draft.data)
                            }
                            .buttonStyle(.plain)
                            .help("预览 \(draft.attachment.name)")
                            .popover(isPresented: Binding(
                                get: { previewID == draft.id },
                                set: { if !$0, previewID == draft.id { previewID = nil } }
                            )) {
                                if let image = NSImage(data: draft.data) {
                                    VStack(spacing: 8) {
                                        Image(nsImage: image)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 420, height: 290)
                                        Text(AttachmentSize.previewCaption(name: draft.attachment.name,
                                                                         size: draft.data.count))
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(RelayPalette.muted)
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                    }
                                    .padding(10)
                                    .accessibilityLabel(draft.attachment.name)
                                } else {
                                    Text("无法预览此图片。").padding(14)
                                }
                            }
                        } else {
                            AttachmentLabel(attachment: draft.attachment)
                        }

                        Button { remove(draft.id) } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 9, weight: .semibold))
                                .frame(width: 20, height: 22)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(RelayPalette.muted)
                        .accessibilityLabel("移除 \(draft.attachment.name)")
                        .help("移除附件")
                    }
                    .padding(.leading, 6)
                    .padding(.trailing, 3)
                    .padding(.vertical, 4)
                    .background(RelayPalette.pane, in: RoundedRectangle(cornerRadius: 8))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(RelayPalette.line)
                            .allowsHitTesting(false)
                    }
                    // 右键复制（Finder / Slack 的思路，和已发附件条同一
                    // 条线）：草稿附件以前只有移除，口令里要引用这个
                    // 文件名得对着截断的名字敲，截图想先贴到别处核对
                    // 也没入口；右键直接复制文件名，图片还能复制图片。
                    .contextMenu {
                        Button("复制文件名") { _ = copyMessageText(draft.attachment.name) }
                        if draft.attachment.isImage, let image = NSImage(data: draft.data) {
                            Button("复制图片") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.writeObjects([image])
                            }
                        }
                    }
                }
                // 一次贴了好几张又都不想要：不用一张张点 ×，点一下全清掉；
                // 只有一张时没必要多一个按钮，只在两张以上出现。
                if drafts.count > 1, let removeAll {
                    Button("全部移除", action: removeAll)
                        .buttonStyle(.borderless)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                        .help("移除全部草稿附件")
                        .accessibilityLabel("移除全部草稿附件")
                }
            }
        }
        .scrollIndicators(.hidden)
    }
}

/// 附件缩略图（Finder / Photos 的文件列表思路）：图片行先看缩略图认出来，
/// 不用一个个点开预览；缩略图用 ImageIO 按 100px 在后台解，20 MB 的大图
/// 也不卡列表；读不到文件时回退到通用图标，不留空白。已发附件条和附件
/// 一览共用这一份，别两处各写一份。
struct AttachmentThumbnail: View {
    let attachment: RelayAttachment
    var url: URL?
    var data: Data?
    @State private var thumbnail: CGImage?

    var body: some View {
        Group {
            if let thumbnail {
                Image(decorative: thumbnail, scale: 1)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: attachment.isImage ? "photo" : "doc")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(RelayPalette.muted)
            }
        }
        .frame(width: 30, height: 24)
        .background(RelayPalette.slip, in: RoundedRectangle(cornerRadius: 4))
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .accessibilityHidden(true)
        .task {
            guard attachment.isImage else { return }
            thumbnail = await Task.detached(priority: .utility) { [data, url] in
                let source = data.flatMap { CGImageSourceCreateWithData($0 as CFData, nil) }
                    ?? url.flatMap { CGImageSourceCreateWithURL($0 as CFURL, nil) }
                guard let source else { return nil as CGImage? }
                let options: [CFString: Any] = [
                    kCGImageSourceCreateThumbnailFromImageAlways: true,
                    kCGImageSourceCreateThumbnailWithTransform: true,
                    kCGImageSourceThumbnailMaxPixelSize: 100,
                ]
                return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
            }.value
        }
    }
}

private struct AttachmentLabel: View {
    let attachment: RelayAttachment
    var url: URL?
    var data: Data?

    var body: some View {
        HStack(spacing: 6) {
            AttachmentThumbnail(attachment: attachment, url: url, data: data)

            VStack(alignment: .leading, spacing: 1) {
                Text(attachment.name)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.ink)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .frame(maxWidth: 145, alignment: .leading)
                // 附件大小：发文件时一眼看出是几百 KB 还是快 20 MB；旧数据没有
                // 大小时不显示，不编造。
                if let size = attachment.size {
                    Text(AttachmentSize.string(bytes: size))
                        .font(.system(size: 10))
                        .foregroundStyle(RelayPalette.muted)
                        .frame(maxWidth: 145, alignment: .leading)
                }
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}
