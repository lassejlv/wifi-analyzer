import Foundation

enum WiFiBand: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case twoPointFour = "2.4 GHz"
    case five = "5 GHz"
    case six = "6 GHz"
    case unknown = "Unknown"

    var id: Self { self }

    var shortName: String {
        switch self {
        case .twoPointFour: "2.4"
        case .five: "5"
        case .six: "6"
        case .unknown: "?"
        }
    }

    var sortIndex: Int {
        switch self {
        case .twoPointFour: 0
        case .five: 1
        case .six: 2
        case .unknown: 3
        }
    }

    var channelDomain: ClosedRange<Double> {
        switch self {
        case .twoPointFour: 0 ... 15
        case .five: 32 ... 181
        case .six: 0 ... 234
        case .unknown: 0 ... 234
        }
    }

    /// Useful for imported scan records. CoreWLAN itself reports the band directly.
    init(frequencyMHz: Int) {
        switch frequencyMHz {
        case 2_400 ..< 2_500: self = .twoPointFour
        case 5_000 ..< 5_925: self = .five
        case 5_925 ..< 7_125: self = .six
        default: self = .unknown
        }
    }
}
