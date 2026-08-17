import Foundation

struct ChannelRecommendation: Identifiable, Hashable, Sendable {
    let band: WiFiBand
    let channel: Int
    let score: Double
    let overlappingAccessPoints: Int
    let explanation: String

    var id: String { "\(band.rawValue)-\(channel)" }
}
