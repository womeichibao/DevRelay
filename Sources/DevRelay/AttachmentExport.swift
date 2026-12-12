import Foundation

/// 附件一览导出到文件夹（Finder 的批量导出思路）：附件在磁盘上是按 id
/// 分目录存的原文件，拷出来不用一个个在 Finder 里定位；同名文件加
/// 序号不覆盖，磁盘上找不到的跳过不报错，调用方按跳过数写一句话。
/// 纯函数，方便测试。
enum AttachmentExport {
    static func saveCopy(from source: URL, to destination: URL) throws {
        let contents = try Data(contentsOf: source, options: .mappedIfSafe)
        try contents.write(to: destination, options: .atomic)
    }

    /// 导出时的目标文件名：同名第二个起加 " (2)"、" (3)"，后缀留在最后；
    /// 没有后缀的直接加序号；名字非法时给“附件”。
    static func uniqueName(_ name: String, used: inout Set<String>) -> String {
        let cleaned = name.trimmed.isEmpty ? "附件" : name.trimmed
        let url = URL(fileURLWithPath: cleaned)
        let ext = url.pathExtension
        let stem = url.deletingPathExtension().lastPathComponent
        var candidate = cleaned
        var index = 2
        while used.contains(candidate) {
            candidate = ext.isEmpty ? "\(stem) (\(index))" : "\(stem) (\(index)).\(ext)"
            index += 1
        }
        used.insert(candidate)
        return candidate
    }

    /// 导出计划：按传入顺序排好，只留磁盘上找得到的；找不到的跳过，
    /// 记一个数，调用方写“已跳过 N 个”时用它。
    static func plan(entries: [BranchAttachmentEntry], url: (RelayAttachment) -> URL?)
        -> (items: [(source: URL, name: String)], skipped: Int) {
        var used: Set<String> = []
        var items: [(source: URL, name: String)] = []
        var skipped = 0
        for entry in entries {
            guard let source = url(entry.attachment),
                  FileManager.default.isReadableFile(atPath: source.path) else {
                skipped += 1
                continue
            }
            items.append((source: source, name: uniqueName(entry.attachment.name, used: &used)))
        }
        return (items, skipped)
    }
}
