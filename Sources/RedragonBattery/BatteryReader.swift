import Foundation
import IOKit.hid

enum BatteryState: Equatable {
    case wireless(Int)
    case wired
    case permissionRequired
    case unavailable
}

enum BatteryReader {
    private static let vendorID = 0x258a
    private static let wiredID = 0x002e
    private static let receiverID = 0x002f

    static func read() -> BatteryState {
        if IOHIDCheckAccess(kIOHIDRequestTypeListenEvent) == kIOHIDAccessTypeDenied {
            return .permissionRequired
        }
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let matches: [[String: Any]] = [wiredID, receiverID].map { productID in
            [kIOHIDVendorIDKey as String: vendorID, kIOHIDProductIDKey as String: productID]
        }
        IOHIDManagerSetDeviceMatchingMultiple(manager, matches as CFArray)

        guard let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else {
            return .unavailable
        }

        var replies: [(productID: Int?, response: [UInt8])] = []

        for device in devices {
            let usagePage = IOHIDDeviceGetProperty(device, kIOHIDPrimaryUsagePageKey as CFString) as? Int
            let usage = IOHIDDeviceGetProperty(device, kIOHIDPrimaryUsageKey as CFString) as? Int
            guard usagePage == 1, usage == 6 else { continue }

            let productID = IOHIDDeviceGetProperty(device, kIOHIDProductIDKey as CFString) as? Int
            guard let response = query(device) else { continue }
            replies.append((productID, response))
        }

        return state(from: replies)
    }

    /// Interprets feature report replies without touching hardware.
    static func state(from replies: [(productID: Int?, response: [UInt8])]) -> BatteryState {
        var wirelessPercentage: Int?
        var wired = false

        for (productID, response) in replies {
            guard response.count >= 4, response[0] == 0x05, response[1] == 0x90 else { continue }

            switch (productID, response[2]) {
            case (wiredID, 0x10):
                wired = true
            case (receiverID, 0x11) where response[3] <= 100:
                wirelessPercentage = Int(response[3])
            default:
                break
            }
        }

        // The wired interface returns a connection flag, not a reliable charge.
        if wired { return .wired }
        if let wirelessPercentage { return .wireless(wirelessPercentage) }
        return .unavailable
    }

    private static func query(_ device: IOHIDDevice) -> [UInt8]? {
        let opened = IOHIDDeviceOpen(device, IOOptionBits(kIOHIDOptionsTypeNone))
        guard opened == kIOReturnSuccess else {
            return nil
        }
        defer { IOHIDDeviceClose(device, IOOptionBits(kIOHIDOptionsTypeNone)) }

        // Redragon's M811RGB-PRO Windows utility sends this feature report to
        // request power status. It changes no button, DPI, or lighting settings.
        var request: [UInt8] = [0x05, 0x90, 0, 0, 0, 0, 0, 0]
        let sent = IOHIDDeviceSetReport(device, kIOHIDReportTypeFeature, 5, &request, request.count)
        guard sent == kIOReturnSuccess else {
            return nil
        }

        Thread.sleep(forTimeInterval: 0.05)
        var response: [UInt8] = [0x05, 0, 0, 0, 0, 0, 0, 0]
        var length = response.count
        let received = IOHIDDeviceGetReport(device, kIOHIDReportTypeFeature, 5, &response, &length)
        guard received == kIOReturnSuccess, length == response.count else {
            return nil
        }
        return response
    }
}
