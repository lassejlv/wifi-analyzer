import Foundation

enum ChannelWidth: Hashable, Codable, Sendable {
    case mhz20
    case mhz40
    case mhz80
    case mhz160
    case unknown

    init(coreWLANValue: Int) {
        switch coreWLANValue {
        case 1: self = .mhz20
        case 2: self = .mhz40
        case 3: self = .mhz80
        case 4: self = .mhz160
        default: self = .unknown
        }
    }

    var megahertz: Int? {
        switch self {
        case .mhz20: 20
        case .mhz40: 40
        case .mhz80: 80
        case .mhz160: 160
        case .unknown: nil
        }
    }

    var displayName: String {
        megahertz.map { "\($0) MHz" } ?? "Unknown"
    }
}
