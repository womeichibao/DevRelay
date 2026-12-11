import Foundation
import ImageIO
import PDFKit
import UniformTypeIdentifiers

struct RelayAttachment: Codable, Identifiable, Equatable, Sendable {
    var id = UUID()
    let name: String
    let isImage: Bool
    /// 文件大小（字节）：发文件时一眼看出是几百 KB 还是快 20 MB，快到上限时
    /// 心里有数；旧数据没有大小时为 nil，不显示，不编造。
    let size: Int?

    /// id 是后加的默认值字段：手写解码，旧数据缺 id 时补一个新的，不整份读坏。
    /// 加了 init(from:) 后合成的 memberwise 初始化就没了，这里把它补回来。
    init(id: UUID = UUID(), name: String, isImage: Bool, size: Int? = nil) {
        self.id = id
        self.name = name
        self.isImage = isImage
        self.size = size
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decode(String.self, forKey: .name)
        isImage = try c.decode(Bool.self, forKey: .isImage)
        size = try c.decodeIfPresent(Int.self, forKey: .size)
    }
}

struct AttachmentDraft: Identifiable, Sendable {
    static let maximumCount = 8
    static let maximumFileSize = 20 * 1024 * 1024
    static let maximumTotalSize = 40 * 1024 * 1024

    let attachment: RelayAttachment
    let data: Data

    var id: UUID { attachment.id }

    init(file url: URL) throws {
        let name = url.lastPathComponent
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        let file = url.resolvingSymlinksInPath()
        let values = try file.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard values.isRegularFile == true else { throw RelayError("请选择文件。文件夹可先压缩后添加。") }
        guard (values.fileSize ?? 0) <= Self.maximumFileSize else {
            throw RelayError("「\(name)」超过单个附件 20 MB 的上限。")
        }
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        try self.init(name: name, data: handle.read(upToCount: Self.maximumFileSize + 1) ?? Data())
    }

    init(name: String, data: Data) throws {
        guard data.count <= Self.maximumFileSize else { throw RelayError("单个附件最多 20 MB。") }
        let name = name.components(separatedBy: .controlCharacters).joined(separator: " ").trimmed
        guard !name.isEmpty, name != ".", name != "..", !name.contains("/") else {
            throw RelayError("附件文件名无效。")
        }
        let source = CGImageSourceCreateWithData(data as CFData, nil)
        attachment = RelayAttachment(name: name, isImage: source.map { CGImageSourceGetCount($0) > 0 } ?? false,
                                     size: data.count)
        self.data = data
    }

    /// 拖文件夹进来时展开成里面的文件（Finder / Slack 拖文件夹的思路）：
    /// 只取顶层文件，子文件夹不递归、隐藏文件跳过，读不到的跳过；顺序按
    /// 文件名排，结果稳定。单个文件原样通过，不存在的文件跳过。上限仍由
    /// 调用方按 maximumCount 截，展开本身不截。纯函数，方便测试。
    static func expandingFolders(_ urls: [URL]) -> [URL] {
        var expanded: [URL] = []
        for url in urls {
            var isDirectory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) else { continue }
            guard isDirectory.boolValue else {
                expanded.append(url)
                continue
            }
            let accessing = url.startAccessingSecurityScopedResource()
            defer { if accessing { url.stopAccessingSecurityScopedResource() } }
            guard let children = try? FileManager.default.contentsOfDirectory(
                at: url, includingPropertiesForKeys: [.isRegularFileKey],
                options: [.skipsHiddenFiles]) else { continue }
            let files = children.filter {
                (try? $0.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true
            }
            expanded.append(contentsOf: files.sorted {
                $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending
            })
        }
        return expanded
    }
}

struct RelayInputFile: Sendable {
    let attachment: RelayAttachment
    let url: URL

    static func url(for attachment: RelayAttachment, in directory: URL) -> URL {
        directory.appending(path: attachment.id.uuidString, directoryHint: .isDirectory)
            .appending(path: attachment.name, directoryHint: .notDirectory)
    }

    static func instructions(for files: [Self]) -> String {
        let paths = files.filter { !$0.attachment.isImage }.map { "- \($0.url.path)" }
        guard !paths.isEmpty else { return "" }
        return "\n\n[本地附件]\n需要时读取以下文件，按用户请求处理。\n" + paths.joined(separator: "\n")
    }

    func text() throws -> String {
        let limit = 50_000
        if url.pathExtension.lowercased() == "pdf", let document = PDFDocument(url: url) {
            var pages: [String] = []
            var total = 0
            for index in 0..<document.pageCount {
                guard let page = document.page(at: index)?.string?.trimmed, !page.isEmpty else { continue }
                total += page.count
                guard total <= limit else { throw textLimit() }
                pages.append(page)
            }
            guard !pages.isEmpty else {
                throw RelayError("「\(attachment.name)」没有可提取的文本。可以把相关页面截图后发送。")
            }
            return pages.joined(separator: "\n\n")
        }

        let data = try Data(contentsOf: url)
        guard let value = String(data: data, encoding: .utf8),
              !value.unicodeScalars.contains(where: { $0.value < 32 && ![9, 10, 13].contains($0.value) })
        else {
            throw RelayError("自配模型支持图片、UTF-8 文本和可提取文本的 PDF。请转换「\(attachment.name)」，或选用 Codex / Claude Code 会话。")
        }
        guard value.count <= limit else { throw textLimit() }
        return value
    }

    private func textLimit() -> RelayError {
        RelayError("「\(attachment.name)」超过 5 万字，请截取相关部分再发。")
    }

    func modelImage() throws -> (data: Data, mime: String, fileExtension: String, isOriginal: Bool) {
        let data = try Data(contentsOf: url)
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { throw unreadableImage() }
        let kind = CGImageSourceGetType(source).flatMap { UTType($0 as String) }
        let maximumBytes = 3_500_000
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        let width = properties?[kCGImagePropertyPixelWidth] as? Int ?? 0
        let height = properties?[kCGImagePropertyPixelHeight] as? Int ?? 0
        if data.count <= maximumBytes, max(width, height) <= 3600,
           kind == .png || kind == .jpeg, let mime = kind?.preferredMIMEType,
           let fileExtension = kind?.preferredFilenameExtension {
            return (data, mime, fileExtension, true)
        }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 2400,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            throw unreadableImage()
        }
        let encoded = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(encoded, UTType.jpeg.identifier as CFString, 1, nil)
        else { throw unreadableImage() }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: 0.82] as CFDictionary)
        guard CGImageDestinationFinalize(destination), encoded.length <= maximumBytes else { throw unreadableImage() }
        return (encoded as Data, "image/jpeg", "jpg", false)
    }

    private func unreadableImage() -> RelayError {
        RelayError("无法处理图片「\(attachment.name)」。请尝试保存为 PNG 或 JPEG 后重新添加。")
    }
}
