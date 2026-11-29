// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "AppCloser",
    platforms: [.macOS(.v12)],
    targets: [.executableTarget(name: "AppCloser")],
    swiftLanguageModes: [.v6]
)
