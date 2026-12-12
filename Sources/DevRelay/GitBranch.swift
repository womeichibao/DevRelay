import Foundation

/// 项目目录当前 Git 分支（VS Code / Xcode 状态栏的思路）：项目常指着一个
/// Git worktree，切项目就是切工作区，侧边栏直接写分支名，不用开终端问。
/// 只读 .git/HEAD 文件，不调 git 命令，读不到就返回 nil、不显示。
enum GitBranch {
    /// 返回分支名；HEAD 已分离时返回短哈希；不是 Git 仓库时返回 nil。
    static func current(in directory: String) -> String? {
        guard let head = headContent(in: directory)?.trimmed, !head.isEmpty else { return nil }
        if head.hasPrefix("ref:") {
            let ref = String(head.dropFirst("ref:".count)).trimmed
            if ref.hasPrefix("refs/heads/") { return String(ref.dropFirst("refs/heads/".count)) }
            return ref.isEmpty ? nil : ref
        }
        // 已分离的 HEAD：内容就是提交哈希，取前 7 位。
        let hash = head.split(separator: " ").first.map(String.init) ?? head
        guard hash.count >= 7, hash.allSatisfy({ $0.isHexDigit }) else { return nil }
        return String(hash.prefix(7))
    }

    private static func headContent(in directory: String) -> String? {
        let dotGit = (directory as NSString).appendingPathComponent(".git")
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: dotGit, isDirectory: &isDirectory) else { return nil }
        if isDirectory.boolValue {
            return try? String(contentsOfFile: (dotGit as NSString).appendingPathComponent("HEAD"), encoding: .utf8)
        }
        // worktree 的 .git 是个文本文件，写着 gitdir: <相对路径>。
        guard let pointer = try? String(contentsOfFile: dotGit, encoding: .utf8) else { return nil }
        let line = pointer.trimmed
        guard line.hasPrefix("gitdir:") else { return nil }
        let gitDir = String(line.dropFirst("gitdir:".count)).trimmed
        let resolved = (gitDir as NSString).isAbsolutePath
            ? gitDir
            : (directory as NSString).appendingPathComponent(gitDir)
        return try? String(contentsOfFile: (resolved as NSString).appendingPathComponent("HEAD"), encoding: .utf8)
    }
}

/// 项目工作目录还在不在（VS Code 工作区文件夹丢失时先警告的思路）：
/// 目录被移动、删掉，或者填的是个文件，发送轮次时适配器才报错，
/// 一轮口令白等；侧边栏先写一句警告，改完目录再发。只查是不是
/// 文件夹，不查里面有什么。
enum ProjectDirectory {
    static func exists(_ directory: String) -> Bool {
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: directory, isDirectory: &isDirectory)
            && isDirectory.boolValue
    }
}
