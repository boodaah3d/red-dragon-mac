import Testing
@testable import RedragonBattery

private let wiredID = 0x002e
private let receiverID = 0x002f

private func reply(_ bytes: [UInt8]) -> [UInt8] {
    bytes + Array(repeating: 0, count: max(0, 8 - bytes.count))
}

@Test func wirelessReplyReturnsPercentage() {
    let state = BatteryReader.state(from: [(receiverID, reply([0x05, 0x90, 0x11, 73]))])
    #expect(state == .wireless(73))
}

@Test func wirelessPercentageBoundsAreAccepted() {
    #expect(BatteryReader.state(from: [(receiverID, reply([0x05, 0x90, 0x11, 0]))]) == .wireless(0))
    #expect(BatteryReader.state(from: [(receiverID, reply([0x05, 0x90, 0x11, 100]))]) == .wireless(100))
}

@Test func outOfRangePercentageIsUnavailable() {
    let state = BatteryReader.state(from: [(receiverID, reply([0x05, 0x90, 0x11, 101]))])
    #expect(state == .unavailable)
}

@Test func wiredReplyReturnsWiredWithoutPercentage() {
    let state = BatteryReader.state(from: [(wiredID, reply([0x05, 0x90, 0x10, 55]))])
    #expect(state == .wired)
}

@Test func wiredTakesPrecedenceOverStaleWirelessReading() {
    let state = BatteryReader.state(from: [
        (receiverID, reply([0x05, 0x90, 0x11, 80])),
        (wiredID, reply([0x05, 0x90, 0x10, 0])),
    ])
    #expect(state == .wired)
}

@Test func flagFromTheWrongDeviceIsIgnored() {
    #expect(BatteryReader.state(from: [(wiredID, reply([0x05, 0x90, 0x11, 50]))]) == .unavailable)
    #expect(BatteryReader.state(from: [(receiverID, reply([0x05, 0x90, 0x10, 50]))]) == .unavailable)
}

@Test func malformedRepliesAreUnavailable() {
    #expect(BatteryReader.state(from: []) == .unavailable)
    #expect(BatteryReader.state(from: [(receiverID, reply([0x04, 0x90, 0x11, 50]))]) == .unavailable)
    #expect(BatteryReader.state(from: [(receiverID, reply([0x05, 0x91, 0x11, 50]))]) == .unavailable)
    #expect(BatteryReader.state(from: [(receiverID, [0x05, 0x90, 0x11])]) == .unavailable)
    #expect(BatteryReader.state(from: [(nil, reply([0x05, 0x90, 0x11, 50]))]) == .unavailable)
}
