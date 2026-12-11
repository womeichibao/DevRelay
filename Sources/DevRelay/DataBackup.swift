import Foundation

/// 数据备份（单机工具的数据兜底思路）：应用里全部的项目、分支、卡片和
/// 模板只有一份本地文件加一个 .bak；换电脑、重装前，先把整份数据导成
/// 一个 JSON 文件，需要时再从这个文件恢复。导出和导入是纯函数，方便测试。
enum DataBackup {
    /// 导出整份数据：和磁盘保存用同一份编码（prettyPrinted + sortedKeys），
    /// 导出的文件能直接恢复，也能用文本编辑器打开看。
    static func export(_ data: RelayData) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(data)
    }

    /// 从备份文件恢复：解码失败就抛错，调用方不动现有数据；
    /// 解出来的是 RelayData 就按整份数据算，不再逐项核对。
    static func restore(from data: Data) throws -> RelayData {
        try JSONDecoder().decode(RelayData.self, from: data)
    }
}
