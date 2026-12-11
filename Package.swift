// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RedragonBattery",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "RedragonBattery", targets: ["RedragonBattery"])],
    targets: [
        .executableTarget(name: "RedragonBattery"),
        .testTarget(name: "RedragonBatteryTests", dependencies: ["RedragonBattery"]),
    ]
)
