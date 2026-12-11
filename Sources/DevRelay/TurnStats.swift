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
