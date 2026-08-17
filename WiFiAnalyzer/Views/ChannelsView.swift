import Charts
import SwiftUI

struct ChannelsView: View {
    let networks: [WiFiNetwork]
    @State private var selectedBand: WiFiBand = .twoPointFour

    private var visibleNetworks: [WiFiNetwork] {
        networks.filter { $0.band == selectedBand }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Picker("Band", selection: $selectedBand) {
                    Text("2.4 GHz").tag(WiFiBand.twoPointFour)
                    Text("5 GHz").tag(WiFiBand.five)
                    Text("6 GHz").tag(WiFiBand.six)
                }
                .pickerStyle(.segmented)
                .frame(width: 290)

                Spacer()
                Text("\(visibleNetworks.count) detected access points")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            GroupBox {
                if visibleNetworks.isEmpty {
                    ContentUnavailableView(
                        "No \(selectedBand.rawValue) Networks",
                        systemImage: "chart.xyaxis.line",
                        description: Text("The latest scan did not detect access points in this band.")
                    )
                    .frame(maxWidth: .infinity, minHeight: 360)
                } else {
                    Chart(visibleNetworks) { network in
                        let footprint = ChannelAnalyzer.footprint(
                            channel: network.channel,
                            band: network.band,
                            width: network.channelWidth
                        )
                        RectangleMark(
                            xStart: .value("Lower channel", footprint.lowerBound),
                            xEnd: .value("Upper channel", footprint.upperBound),
                            yStart: .value("Noise floor", -100),
                            yEnd: .value("RSSI", network.rssi)
                        )
                        .foregroundStyle(
                            network.isConnected
                                ? Color.green.opacity(0.72)
                                : selectedBand.color.opacity(opacity(for: network.rssi))
                        )
                        .cornerRadius(3)
                        .annotation(position: .overlay, alignment: .top) {
                            if network.rssi >= -68 {
                                Text(network.ssid)
                                    .font(.caption2)
                                    .lineLimit(1)
                                    .padding(.horizontal, 3)
                                    .foregroundStyle(.white)
                            }
                        }
                        .accessibilityLabel("\(network.ssid), channel \(network.channel), \(network.channelWidth.displayName), \(network.rssi) dBm")
                    }
                    .chartXScale(domain: selectedBand.channelDomain)
                    .chartYScale(domain: -100 ... -30)
                    .chartXAxisLabel("Primary channel (bar width approximates channel width)")
                    .chartYAxisLabel("Signal strength (dBm)")
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: selectedBand == .twoPointFour ? 14 : 12))
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                    .frame(minHeight: 380)
                    .padding(8)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "info.circle")
                    .foregroundStyle(.secondary)
                Text("This graph shows access points detected by CoreWLAN. It does not measure non-Wi-Fi radio-frequency interference, hidden transmitters, airtime use, or client traffic. Wide-channel footprints are estimates centered on the reported primary channel.")
                    .foregroundStyle(.secondary)
            }
            .font(.caption)
        }
        .padding()
    }

    private func opacity(for rssi: Int) -> Double {
        min(0.82, max(0.28, Double(rssi + 100) / 80 + 0.28))
    }
}
