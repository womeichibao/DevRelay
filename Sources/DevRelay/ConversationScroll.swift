import Foundation

/// 对话滚动位置的判定：内容底端与可视区域底部的距离在阈值内时，认为用户已在底部附近，
/// 新消息到来可以自动滚到底；用户已上翻时不自动滚，改为显示“回到最新”按钮。
enum ConversationScroll {
    static func isNearBottom(endMaxY: Double, viewportHeight: Double, threshold: Double = 120) -> Bool {
        endMaxY <= viewportHeight + threshold
    }
}
