import SwiftUI

struct RecommendationsView: View {
    let recommendations: [ChannelRecommendation]

    var body: some View {
        List {
            Section {
                Label {
                    Text("Recommendations are estimates based only on detected Wi-Fi access points. CoreWLAN cannot see every source of interference or current airtime utilization.")
                } icon: {
                    Image(systemName: "info.circle")
                        .foregroundStyle(.secondary)
                }
                .font(.callout)
                .foregroundStyle(.secondary)
            }

            ForEach(recommendations) { recommendation in
                Section(recommendation.band.rawValue) {
                    HStack(alignment: .top, spacing: 14) {
                        VStack(spacing: 2) {
                            Text("Channel")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(recommendation.channel, format: .number)
                                .font(.title2.monospacedDigit().weight(.semibold))
                        }
                        .frame(width: 78)

                        VStack(alignment: .leading, spacing: 5) {
                            HStack(spacing: 6) {
                                Text("Recommended estimate")
                                    .fontWeight(.semibold)
                                Text("ESTIMATE")
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(.quaternary, in: Capsule())
                            }
                            Text(recommendation.explanation)
                                .foregroundStyle(.secondary)
                            Text("Congestion score: \(recommendation.score, format: .number.precision(.fractionLength(2))) · \(recommendation.overlappingAccessPoints) overlaps")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 5)
                }
            }
        }
        .listStyle(.inset)
    }
}
