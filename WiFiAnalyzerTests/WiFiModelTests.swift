import XCTest
@testable import WiFiAnalyzer

final class WiFiModelTests: XCTestCase {
    func testFrequencyBandDetection() {
        XCTAssertEqual(WiFiBand(frequencyMHz: 2_412), .twoPointFour)
        XCTAssertEqual(WiFiBand(frequencyMHz: 5_180), .five)
        XCTAssertEqual(WiFiBand(frequencyMHz: 5_955), .six)
        XCTAssertEqual(WiFiBand(frequencyMHz: 7_200), .unknown)
    }

    func testChannelWidthMapping() {
        XCTAssertEqual(ChannelWidth(coreWLANValue: 1), .mhz20)
        XCTAssertEqual(ChannelWidth(coreWLANValue: 2), .mhz40)
        XCTAssertEqual(ChannelWidth(coreWLANValue: 3), .mhz80)
        XCTAssertEqual(ChannelWidth(coreWLANValue: 4), .mhz160)
        XCTAssertEqual(ChannelWidth(coreWLANValue: 99), .unknown)
    }

    func testRSSIQualityLabelsAtBoundaries() {
        XCTAssertEqual(SignalQuality(rssi: -49), .excellent)
        XCTAssertEqual(SignalQuality(rssi: -50), .good)
        XCTAssertEqual(SignalQuality(rssi: -59), .good)
        XCTAssertEqual(SignalQuality(rssi: -60), .fair)
        XCTAssertEqual(SignalQuality(rssi: -70), .fair)
        XCTAssertEqual(SignalQuality(rssi: -71), .weak)
    }

    func testSNRCalculation() {
        XCTAssertEqual(WiFiNetwork.calculateSNR(rssi: -55, noise: -92), 37)
        XCTAssertNil(WiFiNetwork.calculateSNR(rssi: -55, noise: nil))
    }

    func testPermissionAndWiFiDisabledStatesResolveExplicitly() {
        XCTAssertEqual(ScanStateResolver.state(for: .denied), .permissionDenied)
        XCTAssertEqual(ScanStateResolver.state(for: .servicesDisabled), .locationServicesDisabled)
        XCTAssertEqual(WiFiScannerError.wifiDisabled.errorDescription, "Wi-Fi is turned off.")
    }
}
