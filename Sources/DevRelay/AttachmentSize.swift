import Foundation

/// 附件大小文案（Finder 的思路）：发文件时一眼看出是几百 KB 还是快 20 MB，
/// 快到上限时心里有数；旧数据没有大小时不显示，不编造。
enum AttachmentSize {
    static func string(bytes: Int) -> String {
        if bytes < 1024 { return "\(bytes) B" }
        if bytes < 1024 * 1024 { return "\(bytes / 1024) KB" }
        return String(format: "%.1f MB", Double(bytes) / Double(1024 * 1024))
    }

    /// 草稿附件总计：N 个附件、共 X MB / 40 MB；快到上限时调用方用警告色。
    static func draftSummary(count: Int, totalBytes: Int) -> String {
        "\(count) 个附件 · 共 \(string(bytes: totalBytes)) / \(string(bytes: AttachmentDraft.maximumTotalSize))"
    }

    /// 大图预览的标题行（Preview / Photos 的标题栏思路）：图点开后只看
    /// 画面不知道是哪个文件，名字下面再写大小，同名文件也分得清；
    /// 旧数据没有大小时只写名字，不编造。
    static func previewCaption(name: String, size: Int?) -> String {
        guard let size else { return name }
        return "\(name) · \(string(bytes: size))"
    }

    /// 快到上限：合计达到上限的 80% 就提醒，别等到发送时才报 40 MB 的错。
    static func isNearLimit(totalBytes: Int, limit: Int = AttachmentDraft.maximumTotalSize) -> Bool {
        totalBytes >= limit * 4 / 5
    }
}
