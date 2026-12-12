import Foundation

/// 诊断日志导出到文件（Xcode 控制台导出日志的思路）：复制能贴到 issue 里，
/// 但要发给开发者、或留档时还是文件方便；筛着来源时只导筛出的，和复制
/// 同一口径。纯函数，方便测试。
enum DiagnosticExport {
    /// 单条记录一行：时刻加标签，复制这一条、复制全部、导出文件共用，
    /// 免得三处文案写岔。
    static func line(entry: DiagnosticEntry) -> String {
        "\(RelayTime.clockString(from: entry.date)) \(entry.label)"
    }

    /// 导出正文：和“复制全部 / 复制筛出的”是同一份文本，一行一条、前面带时刻。
    static func text(entries: [DiagnosticEntry]) -> String {
        entries.map { line(entry: $0) }.joined(separator: "\n")
    }

    /// 文件名带导出日期：同一天导两次不撞名字。
    static func filename(date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyyMMdd"
        return "DevRelay-诊断日志-\(formatter.string(from: date)).txt"
    }
}
