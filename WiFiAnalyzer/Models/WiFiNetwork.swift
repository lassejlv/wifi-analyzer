import Foundation

struct WiFiNetwork: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let ssid: String
    let bssid: String
    let rssi: Int
    let noise: Int?
    let channel: Int
    let band: WiFiBand
    let channelWidth: ChannelWidth
    let security: SecurityType
    let phyMode: PHYMode
    let isConnected: Bool

    init(
        id: String? = nil,
        ssid: String,
        bssid: String,
        rssi: Int,
        noise: Int?,
        channel: Int,
        band: WiFiBand,
        channelWidth: ChannelWidth,
        security: SecurityType,
        phyMode: PHYMode,
        isConnected: Bool
    ) {
        self.id = id ?? bssid.lowercased()
        self.ssid = ssid.isEmpty ? "Hidden Network" : ssid
        self.bssid = bssid
        self.rssi = rssi
        self.noise = noise
        self.channel = channel
        self.band = band
        self.channelWidth = channelWidth
        self.security = security
        self.phyMode = phyMode
        self.isConnected = isConnected
    }

    var snr: Int? {
        Self.calculateSNR(rssi: rssi, noise: noise)
    }

    var quality: SignalQuality { SignalQuality(rssi: rssi) }

    var groupingKey: String {
        if ssid == "Hidden Network" {
            return "hidden:\(bssid.lowercased())"
        }
        return "ssid:\(ssid.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current))"
    }

    static func calculateSNR(rssi: Int, noise: Int?) -> Int? {
        guard let noise else { return nil }
        return rssi - noise
    }
}
