import AppKit
import IOKit.hid

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var statusLine: NSMenuItem!
    private var permissionItem: NSMenuItem!
    private var timer: Timer?
    private var refreshing = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let symbol = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "Redragon mouse battery") {
            // A taller canvas raises the glyph by one point without clipping it.
            let image = NSImage(size: NSSize(width: symbol.size.width, height: symbol.size.height + 2), flipped: false) { _ in
                symbol.draw(in: NSRect(origin: NSPoint(x: 0, y: 2), size: symbol.size))
                return true
            }
            image.isTemplate = true
            statusItem.button?.image = image
        }

        let menu = NSMenu()
        statusLine = NSMenuItem(title: "Checking mouse…", action: nil, keyEquivalent: "")
        statusLine.isEnabled = false
        menu.addItem(statusLine)
        menu.addItem(.separator())
        permissionItem = NSMenuItem(title: "Open Input Monitoring Settings…", action: #selector(openInputMonitoringSettings), keyEquivalent: "")
        permissionItem.isHidden = true
        menu.addItem(permissionItem)
        menu.addItem(NSMenuItem(title: "Refresh", action: #selector(refresh), keyEquivalent: "r"))
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q"))
        for item in menu.items { item.target = self }
        statusItem.menu = menu

        if IOHIDCheckAccess(kIOHIDRequestTypeListenEvent) == kIOHIDAccessTypeUnknown {
            _ = IOHIDRequestAccess(kIOHIDRequestTypeListenEvent)
        }
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.refresh()
        }
    }

    @objc private func refresh() {
        guard !refreshing else { return }
        refreshing = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let state = BatteryReader.read()
            DispatchQueue.main.async {
                self?.show(state)
                self?.refreshing = false
            }
        }
    }

    private func show(_ state: BatteryState) {
        permissionItem.isHidden = state != .permissionRequired
        switch state {
        case .wireless(let percentage):
            statusItem.button?.title = " \(percentage)%"
            statusItem.button?.toolTip = "Redragon M811 Pro: \(percentage)%"
            statusLine.title = "Wireless battery: \(percentage)%"
        case .wired:
            statusItem.button?.title = " USB"
            statusItem.button?.toolTip = "Redragon M811 Pro connected by USB"
            statusLine.title = "Connected by USB; charge percentage unavailable"
        case .permissionRequired:
            statusItem.button?.title = " Allow"
            statusItem.button?.toolTip = "Allow Input Monitoring to read the M811 Pro battery"
            statusLine.title = "Input Monitoring access is required"
        case .unavailable:
            statusItem.button?.title = " —"
            statusItem.button?.toolTip = "Redragon M811 Pro battery unavailable"
            statusLine.title = "Mouse or battery reading unavailable"
        }
    }

    @objc private func openInputMonitoringSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") else { return }
        NSWorkspace.shared.open(url)
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
