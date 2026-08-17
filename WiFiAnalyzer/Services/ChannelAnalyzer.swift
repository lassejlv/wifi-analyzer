import Foundation

enum ChannelAnalyzer {
    static func recommendations(
        networks: [WiFiNetwork],
        supportedChannels: [SupportedChannel]
    ) -> [ChannelRecommendation] {
        [WiFiBand.twoPointFour, .five, .six].compactMap { band in
            let candidates = candidateChannels(for: band, supportedChannels: supportedChannels)
            let scoredCandidates = candidates.map { channel in
                    (
                        channel: channel,
                        score: congestionScore(channel: channel, band: band, networks: networks),
                        overlaps: overlapCount(channel: channel, band: band, networks: networks)
                    )
                }
            guard let best = scoredCandidates.min(by: { lhs, rhs in
                lhs.score == rhs.score ? lhs.channel < rhs.channel : lhs.score < rhs.score
            }) else { return nil }

            let bandNetworks = networks.filter { $0.band == band }
            let explanation: String
            if best.overlaps == 0 {
                explanation = "No scanned access points overlap channel \(best.channel). Undetected interference may still be present."
            } else {
                let strongest = bandNetworks
                    .filter { overlaps(candidate: best.channel, network: $0) }
                    .map(\.rssi)
                    .max()
                let strengthText = strongest.map { ", with the strongest at \($0) dBm" } ?? ""
                explanation = "Lowest estimated congestion among eligible channels: \(best.overlaps) overlapping access point\(best.overlaps == 1 ? "" : "s")\(strengthText)."
            }

            return ChannelRecommendation(
                band: band,
                channel: best.channel,
                score: best.score,
                overlappingAccessPoints: best.overlaps,
                explanation: explanation
            )
        }
    }

    static func congestionScore(
        channel: Int,
        band: WiFiBand,
        networks: [WiFiNetwork]
    ) -> Double {
        let candidateRange = footprint(channel: channel, band: band, width: .mhz20)
        return networks
            .filter { $0.band == band }
            .reduce(0) { score, network in
                let networkRange = footprint(
                    channel: network.channel,
                    band: network.band,
                    width: network.channelWidth
                )
                let overlap = overlapFraction(candidateRange, networkRange)
                guard overlap > 0 else { return score }

                let signalWeight = min(1, max(0.05, Double(network.rssi + 100) / 70))
                let widthWeight = Double(network.channelWidth.megahertz ?? 20) / 20
                return score + overlap * signalWeight * widthWeight
            }
    }

    static func footprint(
        channel: Int,
        band: WiFiBand,
        width: ChannelWidth
    ) -> ClosedRange<Double> {
        let megahertz = Double(width.megahertz ?? 20)
        let channelSpacingMHz = band == .twoPointFour ? 5.0 : 5.0
        let halfSpan = (megahertz / channelSpacingMHz) / 2
        return (Double(channel) - halfSpan) ... (Double(channel) + halfSpan)
    }

    private static func candidateChannels(
        for band: WiFiBand,
        supportedChannels: [SupportedChannel]
    ) -> [Int] {
        if band == .twoPointFour { return [1, 6, 11] }

        let supported = Set(
            supportedChannels
                .filter { $0.band == band }
                .map(\.number)
        )
        if !supported.isEmpty { return supported.sorted() }

        switch band {
        case .five:
            return [36, 40, 44, 48, 149, 153, 157, 161]
        case .six:
            return Array(stride(from: 5, through: 229, by: 16))
        default:
            return []
        }
    }

    private static func overlapCount(
        channel: Int,
        band: WiFiBand,
        networks: [WiFiNetwork]
    ) -> Int {
        networks.filter { $0.band == band && overlaps(candidate: channel, network: $0) }.count
    }

    private static func overlaps(candidate: Int, network: WiFiNetwork) -> Bool {
        let candidateRange = footprint(channel: candidate, band: network.band, width: .mhz20)
        let networkRange = footprint(
            channel: network.channel,
            band: network.band,
            width: network.channelWidth
        )
        return overlapFraction(candidateRange, networkRange) > 0
    }

    private static func overlapFraction(
        _ lhs: ClosedRange<Double>,
        _ rhs: ClosedRange<Double>
    ) -> Double {
        let lower = max(lhs.lowerBound, rhs.lowerBound)
        let upper = min(lhs.upperBound, rhs.upperBound)
        guard upper > lower else { return 0 }
        return (upper - lower) / (lhs.upperBound - lhs.lowerBound)
    }
}
