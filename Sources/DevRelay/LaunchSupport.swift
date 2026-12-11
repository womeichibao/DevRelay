import AppKit
import Foundation

enum LaunchSupport {
    static func command(_ provider: Provider) throws -> (url: URL, environment: [String: String]) {
        let variables = ProcessInfo.processInfo.environment
        let fileManager = FileManager.default
        let root = fileManager.homeDirectoryForCurrentUser
        let nvm = root.appending(path: ".nvm/versions/node", directoryHint: .isDirectory)
        let nodeVersions = (try? fileManager.contentsOfDirectory(atPath: nvm.path)) ?? []
        let nodeBins = nodeVersions.sorted { $0.compare($1, options: .numeric) == .orderedDescending }
            .map { nvm.appending(path: $0).appending(path: "bin").path }
        let inherited = (variables["PATH"] ?? "").split(separator: ":").map(String.init)
        let paths = inherited + [
            root.appending(path: ".local/bin").path,
            root.appending(path: ".volta/bin").path,
            root.appending(path: ".asdf/shims").path,
            "/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin", "/usr/sbin", "/sbin",
        ] + nodeBins
        let executable: String
        let override: String
        switch provider {
        case .codex:
            executable = "codex"
            override = "DEVRELAY_CODEX_BIN"
        case .claude:
            executable = "claude"
            override = "DEVRELAY_CLAUDE_BIN"
        case .compatible:
            throw RelayError("自配模型使用 HTTP 连接。")
        }

        let selected = variables[override] ?? paths.map { $0 + "/" + executable }
            .first { fileManager.isExecutableFile(atPath: $0) }
        guard let selected, selected.hasPrefix("/"), fileManager.isExecutableFile(atPath: selected) else {
            throw RelayError("找不到 \(provider.title) CLI。安装后重试，或用 \(override) 指定可执行文件。")
        }

        var environment = variables
        let url = URL(fileURLWithPath: selected)
        environment["PATH"] = ([url.deletingLastPathComponent().path] + paths).joined(separator: ":")
        if provider == .claude {
            environment.removeValue(forKey: "CLAUDECODE")
            environment.removeValue(forKey: "CLAUDE_CODE_ENTRYPOINT")
        }
        return (url, environment)
    }

    static func dataURL() throws -> URL {
        let custom = ProcessInfo.processInfo.environment["DEVRELAY_DATA_DIR"]
        let folder = try custom.map { URL(fileURLWithPath: $0, isDirectory: true) }
            ?? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                       appropriateFor: nil, create: true).appending(path: "DevRelay")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appending(path: "workspace.json")
    }
}
