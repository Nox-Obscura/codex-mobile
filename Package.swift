// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CodexMobile",
    platforms: [.iOS(.v26)],
    products: [.library(name: "CodexMobile", targets: ["CodexMobile"])],
    targets: [.target(name: "CodexMobile", path: "Sources")]
)
