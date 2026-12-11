import Foundation

/// 轮次耗时统计（Linear / GitHub Actions 的运行耗时思路）：上一轮用了多久
/// 只记一条，跑得慢是偶然还是常态看不出来；按分支攒一个本会话的统计，
//  几轮、平均多久、最长多久，分支设置里一眼看到。只记内存，不进磁盘。
struct TurnStats: Equatable, Sendable {
    var count = 0
    var total: TimeInterval = 0
    var longest: TimeInterval = 0

    var average: TimeInterval { count == 0 ? 0 : total / Double(count) }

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
