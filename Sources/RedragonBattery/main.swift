import AppKit

if CommandLine.arguments.contains("--once") {
    switch BatteryReader.read() {
    case .wireless(let percentage): print("Wireless: \(percentage)%")
    case .wired: print("Wired (USB); percentage unavailable")
    case .permissionRequired: print("Input Monitoring permission required")
    case .unavailable: print("Mouse unavailable")
    }
} else {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}
