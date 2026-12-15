// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TapTapCore",
    platforms: [.iOS("27.0"), .watchOS("27.0")],
    products: [.library(name: "TapTapCore", targets: ["TapTapCore"])],
    targets: [.target(name: "TapTapCore")]
)
