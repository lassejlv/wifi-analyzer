import XCTest
@testable import WiFiAnalyzer

final class NetworkGroupingTests: XCTestCase {
    func testGroupsMultipleBSSIDsUnderOneSSID() throws {
        let first = makeNetwork(ssid: "Office", bssid: "AA:00:00:00:00:01", rssi: -45)
        let second = makeNetwork(ssid: "Office", bssid: "AA:00:00:00:00:02", rssi: -62)
        let guest = makeNetwork(ssid: "Guest", bssid: "BB:00:00:00:00:01", rssi: -50)

        let groups = NetworkGrouping.group([first, second, guest])
        XCTAssertEqual(groups.count, 2)

        let office = try XCTUnwrap(groups.first { $0.ssid == "Office" })
        XCTAssertEqual(office.accessPoints.count, 2)
        XCTAssertEqual(Set(office.accessPoints.map(\.bssid)), Set([first.bssid, second.bssid]))
        XCTAssertEqual(office.representative.bssid, first.bssid)

        let rows = NetworkTableRow.rows(from: [office])
        XCTAssertEqual(rows.first?.children?.count, 2)
    }

    func testHiddenNetworksRemainSeparate() {
        let first = makeNetwork(ssid: "", bssid: "AA:00:00:00:00:01", rssi: -45)
        let second = makeNetwork(ssid: "", bssid: "AA:00:00:00:00:02", rssi: -62)

        XCTAssertEqual(NetworkGrouping.group([first, second]).count, 2)
    }

    private func makeNetwork(ssid: String, bssid: String, rssi: Int) -> WiFiNetwork {
        WiFiNetwork(
            ssid: ssid,
            bssid: bssid,
            rssi: rssi,
            noise: -92,
            channel: 6,
            band: .twoPointFour,
            channelWidth: .mhz20,
            security: .wpa2Personal,
            phyMode: .wifiN,
            isConnected: false
        )
    }
}
