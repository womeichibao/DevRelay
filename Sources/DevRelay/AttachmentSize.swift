import Foundation

/// 附件大小文案（Finder 的思路）：发文件时一眼看出是几百 KB 还是快 20 MB，
/// 快到上限时心里有数；旧数据没有大小时不显示，不编造。
enum AttachmentSize {
    static func string(bytes: Int) -> String {
        if bytes < 1024 { return "\(bytes) B" }
        if bytes < 1024 * 1024 { return "\(bytes / 1024) KB" }
        return String(format: "%.1f MB", Double(bytes) / Double(1024 * 1024))
    }
}
