import Foundation

struct SupportedChannel: Hashable, Sendable {
    let number: Int
    let band: WiFiBand
}

struct WiFiScanSnapshot: Sendable {
    let networks: [WiFiNetwork]
    let supportedChannels: [SupportedChannel]
    let interfaceName: String
    let scannedAt: Date
}
