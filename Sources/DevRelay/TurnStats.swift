import Foundation

/// 轮次耗时统计（Linear / GitHub Actions 的运行耗时思路）：上一轮用了多久
/// 只记一条，跑得慢是偶然还是常态看不出来；按分支攒一个统计，几轮、平均
/// 多久、最长多久，分支设置里一眼看到。只记成功跑完的轮次，失败和中止不记。
/// 统计存在分支记录里、随数据进磁盘，重启应用后还在。
struct TurnStats: Codable, Equatable, Sendable {
    var count = 0
    var total: TimeInterval = 0
    var longest: TimeInterval = 0

    var average: TimeInterval { count == 0 ? 0 : total / Double(count) }

    /// 合成 Codable 解码时非可选字段缺键会直接抛错；这里手写解码，
    /// 缺的字段按默认值补，旧数据升级时不会整份读坏。
    init(count: Int = 0, total: TimeInterval = 0, longest: TimeInterval = 0) {
        self.count = count
        self.total = total
        self.longest = longest
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        count = try c.decodeIfPresent(Int.self, forKey: .count) ?? 0
        total = try c.decodeIfPresent(TimeInterval.self, forKey: .total) ?? 0
        longest = try c.decodeIfPresent(TimeInterval.self, forKey: .longest) ?? 0
    }

    mutating func record(_ duration: TimeInterval) {
        let seconds = max(0, duration)
        count += 1
        total += seconds
        longest = max(longest, seconds)
    }

    /// 一行文案：没跑过轮次时为 nil，分支设置里不显示这一行。
    var summary: String? {
        guard count > 0 else { return nil }
        return "本会话 \(count) 轮 · 平均 \(RelayTime.durationString(seconds: Int(average))) · 最长 \(RelayTime.durationString(seconds: Int(longest)))"
    }
}

/// 最近一轮的记录（GitHub Actions 的运行记录思路）：耗时统计只说几轮、
/// 平均多久，看不出上一轮什么时候跑的、跑成还是跑挂了；按分支留最近
/// 10 轮的记录，分支设置里一眼看到最近都跑了什么。只记时间、用时和
/// 结果，不记口令正文，免得记录本身又占一堆地方。
struct TurnRecord: Codable, Equatable, Sendable {
    enum Outcome: String, Codable, Sendable {
        case success, failed, cancelled

        var title: String {
            switch self {
            case .success: "成功"
            case .failed: "失败"
            case .cancelled: "已中止"
            }
        }
    }

    var started = Date()
    var duration: TimeInterval = 0
    var outcome: Outcome = .success
    /// 失败那轮的原因（GitHub Actions 的运行记录里失败行也写原因）：
    /// 最近轮次只写“失败”两个字，事后翻记录不知道是断网、密钥错还是
    /// 服务端报错；成功和中止的轮次不记，旧数据没有该字段时为 nil。
    var error: String?

    /// 回答那轮的模型（GitHub Actions 的运行记录里每行也写用的什么镜像）：
    /// 分支中途换过模型时，翻最近轮次才知道那轮是谁答的；没选具体模型时
    /// 记提供方名，不编造模型 id。旧数据没有该字段时为 nil，不显示。
    var model: String?

    init(started: Date = Date(), duration: TimeInterval = 0, outcome: Outcome = .success,
         error: String? = nil, model: String? = nil) {
        self.started = started
        self.duration = duration
        self.outcome = outcome
        self.error = error
        self.model = model
    }

    /// 同 TurnStats：手写解码，缺键时按默认值补，旧数据升级时不会整份读坏。
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        started = try c.decodeIfPresent(Date.self, forKey: .started) ?? Date()
        duration = try c.decodeIfPresent(TimeInterval.self, forKey: .duration) ?? 0
        outcome = try c.decodeIfPresent(Outcome.self, forKey: .outcome) ?? .success
        error = try c.decodeIfPresent(String.self, forKey: .error)
        model = try c.decodeIfPresent(String.self, forKey: .model)
    }
}

/// 最近轮次列表的维护：新记录追加在末尾，只留最近 10 条，旧的丢掉；
/// 列表本身存在分支记录里、随数据进磁盘。纯函数，方便测试。
enum TurnLog {
    static let limit = 10

    static func appending(_ record: TurnRecord, to records: [TurnRecord]) -> [TurnRecord] {
        Array((records + [record]).suffix(limit))
    }

    /// 最近轮次的结果汇总（GitHub Actions 运行列表顶部的成功/失败计数
    /// 思路）：逐行看 10 条才知道这个分支最近稳不稳，汇总一行先说清
    /// 成功几轮、失败几轮、已中止几轮；没有的那类不写，免得一行全是
    /// 0。没有记录时为 nil，分支设置里不显示。
    static func summary(of records: [TurnRecord]) -> String? {
        guard !records.isEmpty else { return nil }
        let success = records.count { $0.outcome == .success }
        let failed = records.count { $0.outcome == .failed }
        let cancelled = records.count { $0.outcome == .cancelled }
        var parts = ["最近 \(records.count) 轮"]
        if success > 0 { parts.append("成功 \(success)") }
        if failed > 0 { parts.append("失败 \(failed)") }
        if cancelled > 0 { parts.append("已中止 \(cancelled)") }
        return parts.joined(separator: " · ")
    }

    /// 一条最近轮次记录的单行文案（GitHub Actions 运行行复制的思路，
    /// 和诊断日志单行复制同一条线）：分支设置里右键复制这一轮时，
    /// 开始时刻、用时、模型、结果一行带走，失败原因跟在后面；没记
    /// 模型或原因的旧记录不写那一段，不编造。
    static func line(_ record: TurnRecord) -> String {
        var parts = [RelayTime.fullString(from: record.started),
                     "用时 \(RelayTime.durationString(seconds: Int(record.duration)))"]
        if let model = record.model, !model.trimmed.isEmpty {
            parts.append(model.trimmed)
        }
        parts.append(record.outcome.title)
        if let error = record.error, !error.trimmed.isEmpty {
            parts.append(error.trimmed)
        }
        return parts.joined(separator: " · ")
    }

    /// 全部最近轮次的整份文案（GitHub Actions 运行列表复制的思路，和
    /// 诊断日志复制全部同一条线）：分支最近稳不稳要整份贴进汇报时，
    /// 一行一条、和分支设置里列的顺序一样最新在上，不用逐条右键抄；
    /// 没有记录时为空串，界面上不给入口。
    static func text(_ records: [TurnRecord]) -> String {
        records.reversed().map(line).joined(separator: "\n")
    }
}
