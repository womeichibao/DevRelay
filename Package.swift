// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DevRelay",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "DevRelay", targets: ["DevRelay"])],
    targets: [.executableTarget(name: "DevRelay", resources: [.process("Resources")])]
)
