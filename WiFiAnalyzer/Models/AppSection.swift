import Foundation

enum AppSection: String, CaseIterable, Hashable, Identifiable {
    case networks = "Networks"
    case channels = "Channels"
    case recommendations = "Recommendations"
    case privacy = "Privacy"

    var id: Self { self }

    var systemImage: String {
        switch self {
        case .networks: "wifi"
        case .channels: "chart.xyaxis.line"
        case .recommendations: "lightbulb"
        case .privacy: "hand.raised"
        }
    }
}

enum AutoScanInterval: Int, CaseIterable, Identifiable {
    case off = 0
    case twoSeconds = 2
    case fiveSeconds = 5
    case tenSeconds = 10

    var id: Self { self }

    var displayName: String {
        self == .off ? "Off" : "Every \(rawValue) seconds"
    }
}

enum NetworkSort: String, CaseIterable, Identifiable {
    case signal = "Signal Strength"
    case channel = "Channel"
    case ssid = "SSID"
    case band = "Band"

    var id: Self { self }
}
