import CryptoKit
import Darwin
import Foundation

protocol CodexTransport: AnyObject {
    func send(_ data: Data, deadline: DispatchTime) throws
    func receive(deadline: DispatchTime) throws -> Data
    /// 中断正在等待的接收：关闭后，阻塞中的 receive 会抛错。重复调用无害。
    func close()
}

private let maximumMessageBytes = 32 * 1024 * 1024

private func ioFailure(_ operation: String) -> RelayError {
    RelayError("Codex \(operation)失败。\(String(cString: strerror(errno)))")
}

private func awaitDescriptor(_ descriptor: Int32, event: Int16, deadline: DispatchTime) throws {
    var item = pollfd(fd: descriptor, events: event, revents: 0)
    while true {
        let now = DispatchTime.now().uptimeNanoseconds
        guard now < deadline.uptimeNanoseconds else { throw RelayError("等待 Codex 响应超时。") }
        let remaining = deadline.uptimeNanoseconds - now
        let milliseconds = Int32(min((remaining + 999_999) / 1_000_000, UInt64(Int32.max)))
        let status = Darwin.poll(&item, 1, milliseconds)
        if status > 0 { return }
        if status == 0 { throw RelayError("等待 Codex 响应超时。") }
        if errno != EINTR { throw ioFailure("连接检查") }
    }
}

private final class DescriptorStream {
    private let descriptor: Int32
    private var buffer = Data()

    init(_ descriptor: Int32) {
        self.descriptor = descriptor
    }

    func read(count: Int, deadline: DispatchTime) throws -> Data {
        while buffer.count < count { try fill(deadline: deadline) }
        let bytes = Data(buffer.prefix(count))
        buffer.removeFirst(count)
        return bytes
    }

    func read(until delimiter: Data, limit: Int, deadline: DispatchTime) throws -> Data {
        while true {
            if let match = buffer.range(of: delimiter) {
                guard buffer.distance(from: buffer.startIndex, to: match.lowerBound) <= limit else {
                    throw RelayError("Codex App Server 消息超过大小上限。")
                }
                let value = Data(buffer[..<match.lowerBound])
                buffer.removeSubrange(buffer.startIndex..<match.upperBound)
                return value
            }
            guard buffer.count <= limit else { throw RelayError("Codex App Server 消息超过大小上限。") }
            try fill(deadline: deadline)
        }
    }

    private func fill(deadline: DispatchTime) throws {
        var bytes = [UInt8](repeating: 0, count: 16_384)
        while true {
            try awaitDescriptor(descriptor, event: Int16(POLLIN), deadline: deadline)
            let count = bytes.withUnsafeMutableBytes { Darwin.read(descriptor, $0.baseAddress, $0.count) }
            if count > 0 {
                buffer.append(contentsOf: bytes.prefix(count))
                return
            }
            if count == 0 { throw RelayError("Codex App Server 已关闭连接。") }
            if errno != EINTR && errno != EAGAIN { throw ioFailure("读取") }
        }
    }
}

private func sendBytes(_ bytes: Data, to descriptor: Int32, deadline: DispatchTime) throws {
    try bytes.withUnsafeBytes { raw in
        guard let start = raw.baseAddress else { return }
        var offset = 0
        while offset < raw.count {
            try awaitDescriptor(descriptor, event: Int16(POLLOUT), deadline: deadline)
            let written = Darwin.write(descriptor, start.advanced(by: offset), raw.count - offset)
            if written > 0 {
                offset += written
            } else if written == 0 {
                throw RelayError("Codex App Server 已关闭连接。")
            } else if errno != EINTR && errno != EAGAIN {
                throw ioFailure("写入")
            }
        }
    }
}

private func configureDescriptor(_ descriptor: Int32) throws {
    let flags = fcntl(descriptor, F_GETFL)
    guard flags >= 0, fcntl(descriptor, F_SETFL, flags | O_NONBLOCK) != -1,
          fcntl(descriptor, F_SETNOSIGPIPE, 1) != -1
    else { throw ioFailure("连接配置") }
}

final class CodexPipeTransport: CodexTransport {
    private let process: Process
    private let input: FileHandle
    private let output: FileHandle
    private let reader: DescriptorStream

    init(command: (url: URL, environment: [String: String]), directory: String?) throws {
        let process = Process()
        process.executableURL = command.url
        process.arguments = ["app-server", "--stdio"]
        process.environment = command.environment
        if let directory { process.currentDirectoryURL = URL(fileURLWithPath: directory, isDirectory: true) }
        let requestPipe = Pipe()
        let responsePipe = Pipe()
        process.standardInput = requestPipe
        process.standardOutput = responsePipe
        process.standardError = FileHandle.nullDevice
        input = requestPipe.fileHandleForWriting
        output = responsePipe.fileHandleForReading
        reader = DescriptorStream(output.fileDescriptor)
        self.process = process
        try configureDescriptor(input.fileDescriptor)
        try configureDescriptor(output.fileDescriptor)
        try process.run()
    }

    deinit {
        try? input.close()
        if process.isRunning { process.terminate() }
        try? output.close()
    }

    func send(_ data: Data, deadline: DispatchTime) throws {
        var line = data
        line.append(0x0a)
        try sendBytes(line, to: input.fileDescriptor, deadline: deadline)
    }

    func receive(deadline: DispatchTime) throws -> Data {
        try reader.read(until: Data([0x0a]), limit: maximumMessageBytes, deadline: deadline)
    }

    func close() {
        try? input.close()
        if process.isRunning { process.terminate() }
        try? output.close()
    }
}

final class CodexSocketTransport: CodexTransport {
    private let descriptor: Int32
    private let reader: DescriptorStream

    init(path: String, deadline: DispatchTime) throws {
        let descriptor = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
        guard descriptor >= 0 else { throw ioFailure("创建连接") }
        var established = false
        defer {
            if !established { Darwin.close(descriptor) }
        }
        try configureDescriptor(descriptor)
        _ = fcntl(descriptor, F_SETFD, FD_CLOEXEC)
        var address = sockaddr_un()
        let bytes = Array(path.utf8CString)
        guard bytes.count <= MemoryLayout.size(ofValue: address.sun_path) else {
            throw RelayError("Codex App Server 的 socket 路径过长。")
        }
        let length = MemoryLayout<sockaddr_un>.offset(of: \.sun_path)! + bytes.count
        address.sun_family = sa_family_t(AF_UNIX)
        address.sun_len = UInt8(length)
        withUnsafeMutableBytes(of: &address.sun_path) { destination in
            for (index, byte) in bytes.enumerated() { destination[index] = UInt8(bitPattern: byte) }
        }
        let result = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                Darwin.connect(descriptor, $0, socklen_t(length))
            }
        }
        if result != 0 {
            guard errno == EINPROGRESS else { throw ioFailure("连接本机 App Server") }
            try awaitDescriptor(descriptor, event: Int16(POLLOUT), deadline: deadline)
            var socketError: Int32 = 0
            var size = socklen_t(MemoryLayout<Int32>.size)
            guard getsockopt(descriptor, SOL_SOCKET, SO_ERROR, &socketError, &size) == 0 else {
                throw ioFailure("检查 App Server 连接")
            }
            guard socketError == 0 else {
                throw RelayError("连接 Codex App Server 失败。\(String(cString: strerror(socketError)))")
            }
        }
        var peer: uid_t = 0
        var group: gid_t = 0
        guard getpeereid(descriptor, &peer, &group) == 0, peer == geteuid() else {
            throw RelayError("Codex App Server 由另一个系统用户运行。")
        }
        let reader = DescriptorStream(descriptor)
        let key = Data((0..<16).map { _ in UInt8.random(in: .min ... .max) }).base64EncodedString()
        let request = [
            "GET / HTTP/1.1", "Host: localhost", "Upgrade: websocket", "Connection: Upgrade",
            "Sec-WebSocket-Key: \(key)", "Sec-WebSocket-Version: 13", "", "",
        ].joined(separator: "\r\n")
        try sendBytes(Data(request.utf8), to: descriptor, deadline: deadline)
        let response = try reader.read(until: Data("\r\n\r\n".utf8), limit: 16_384, deadline: deadline)
        let lines = String(decoding: response, as: UTF8.self).components(separatedBy: "\r\n")
        let accept = Data(Insecure.SHA1.hash(data: Data((key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").utf8)))
            .base64EncodedString()
        guard lines.first?.split(separator: " ").dropFirst().first == "101",
              lines.dropFirst().contains(where: { line in
                  let fields = line.split(separator: ":", maxSplits: 1)
                  return fields.count == 2 && fields[0].lowercased() == "sec-websocket-accept"
                      && String(fields[1]).trimmed == accept
              })
        else { throw RelayError("Codex App Server 拒绝了 WebSocket 握手。") }
        self.descriptor = descriptor
        self.reader = reader
        established = true
    }

    deinit { Darwin.close(descriptor) }

    func send(_ data: Data, deadline: DispatchTime) throws {
        try sendFrame(opcode: 1, payload: data, deadline: deadline)
    }

    func close() {
        Darwin.close(descriptor)
    }

    func receive(deadline: DispatchTime) throws -> Data {
        var message = Data()
        var continuing = false
        while true {
            let header = Array(try reader.read(count: 2, deadline: deadline))
            let opcode = header[0] & 0x0f
            let finished = header[0] & 0x80 != 0
            guard header[0] & 0x70 == 0, header[1] & 0x80 == 0 else {
                throw RelayError("Codex App Server 返回了无效的 WebSocket 帧。")
            }
            var length = UInt64(header[1] & 0x7f)
            if length >= 126 {
                let size = length == 126 ? 2 : 8
                length = try reader.read(count: size, deadline: deadline).reduce(0) { ($0 << 8) | UInt64($1) }
            }
            guard length <= UInt64(maximumMessageBytes - message.count) else {
                throw RelayError("Codex App Server 消息超过大小上限。")
            }
            if opcode >= 8 && (!finished || length > 125) {
                throw RelayError("Codex App Server 返回了无效的 WebSocket 控制帧。")
            }
            let payload = try reader.read(count: Int(length), deadline: deadline)
            switch opcode {
            case 8:
                try? sendFrame(opcode: 8, payload: payload, deadline: deadline)
                throw RelayError("Codex App Server 已关闭连接。")
            case 9:
                try sendFrame(opcode: 10, payload: payload, deadline: deadline)
            case 10:
                continue
            case 0 where continuing, 1 where !continuing:
                message.append(payload)
                if finished { return message }
                continuing = true
            default:
                throw RelayError("Codex App Server 返回了不受支持的 WebSocket 帧。")
            }
        }
    }

    private func sendFrame(opcode: UInt8, payload: Data, deadline: DispatchTime) throws {
        var frame = Data([0x80 | opcode])
        if payload.count < 126 {
            frame.append(0x80 | UInt8(payload.count))
        } else {
            let size = payload.count <= Int(UInt16.max) ? 2 : 8
            frame.append(size == 2 ? 0xfe : 0xff)
            for index in (0..<size).reversed() {
                frame.append(UInt8(truncatingIfNeeded: payload.count >> (index * 8)))
            }
        }
        let mask = (0..<4).map { _ in UInt8.random(in: .min ... .max) }
        frame.append(contentsOf: mask)
        frame.append(contentsOf: payload.enumerated().map { index, byte in byte ^ mask[index % 4] })
        try sendBytes(frame, to: descriptor, deadline: deadline)
    }
}
