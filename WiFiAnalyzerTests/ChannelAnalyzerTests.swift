import XCTest
@testable import WiFiAnalyzer

final class ChannelAnalyzerTests: XCTestCase {
    func testCongestionScorePenalizesStrongOverlap() {
        let busyNetwork = makeNetwork(
            bssid: "00:00:00:00:00:01",
            rssi: -40,
            channel: 36,
            band: .five,
            width: .mhz80
        )

        let busyScore = ChannelAnalyzer.congestionScore(
            channel: 36,
            band: .five,
            networks: [busyNetwork]
        )
        let clearScore = ChannelAnalyzer.congestionScore(
            channel: 149,
            band: .five,
            networks: [busyNetwork]
        )

        XCTAssertGreaterThan(busyScore, clearScore)
        XCTAssertEqual(clearScore, 0)
    }

    func testCongestionScoreAccountsForChannelWidth() {
        let narrow = makeNetwork(
            bssid: "00:00:00:00:00:01",
            rssi: -55,
            channel: 44,
            band: .five,
            width: .mhz20
        )
        let wide = makeNetwork(
            bssid: "00:00:00:00:00:02",
            rssi: -55,
            channel: 44,
            band: .five,
            width: .mhz80
        )

        let narrowScore = ChannelAnalyzer.congestionScore(
            channel: 44,
            band: .five,
            networks: [narrow]
        )
        let wideScore = ChannelAnalyzer.congestionScore(
            channel: 44,
            band: .five,
            networks: [wide]
        )

        XCTAssertGreaterThan(wideScore, narrowScore)
    }

    func testTwoPointFourRecommendationsOnlyUseOneSixOrEleven() {
        let recommendations = ChannelAnalyzer.recommendations(
            networks: [],
            supportedChannels: []
        )
        let channel = recommendations.first { $0.band == .twoPointFour }?.channel
        XCTAssertNotNil(channel)
        if let channel {
            XCTAssertTrue([1, 6, 11].contains(channel))
        }
    }

    private func makeNetwork(
        bssid: String,
        rssi: Int,
        channel: Int,
        band: WiFiBand,
        width: ChannelWidth
    ) -> WiFiNetwork {
        WiFiNetwork(
            ssid: "Test",
            bssid: bssid,
            rssi: rssi,
            noise: -92,
            channel: channel,
            band: band,
            channelWidth: width,
            security: .wpa3Personal,
            phyMode: .wifiAX,
            isConnected: false
        )
    }
}
