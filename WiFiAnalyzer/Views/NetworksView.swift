import SwiftUI

struct NetworksView: View {
    @ObservedObject var model: WiFiViewModel

    private var selection: Binding<String?> {
        Binding(
            get: { model.selectedRowID },
            set: { model.selectNetwork($0) }
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            NetworkFilterBar(model: model)
            Divider()

            Table(model.tableRows, children: \.children, selection: selection) {
                TableColumn("SSID") { row in
                    HStack(spacing: 6) {
                        if row.isConnected {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                                .help("Currently connected")
                        }
                        Text(row.ssid)
                            .fontWeight(row.isConnected ? .semibold : .regular)
                            .lineLimit(1)
                    }
                }
                .width(min: 140, ideal: 185, max: 280)

                TableColumn("BSSID") { row in
                    Text(row.bssid)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(row.accessPointCount > 1 ? .secondary : .primary)
                        .lineLimit(1)
                }
                .width(min: 120, ideal: 140)

                TableColumn("Signal") { row in
                    HStack(spacing: 5) {
                        Circle()
                            .fill(row.network.quality.color)
                            .frame(width: 7, height: 7)
                        Text("\(row.rssi) dBm")
                            .monospacedDigit()
                    }
                    .help(row.network.quality.rawValue)
                }
                .width(min: 78, ideal: 88)

                TableColumn("Noise") { row in
                    Text(row.noise.map { "\($0) dBm" } ?? "—")
                        .monospacedDigit()
                        .foregroundStyle(row.noise == nil ? .tertiary : .primary)
                }
                .width(min: 64, ideal: 72)

                TableColumn("SNR") { row in
                    Text(row.snr.map { "\($0) dB" } ?? "—")
                        .monospacedDigit()
                        .foregroundStyle(row.snr == nil ? .tertiary : .primary)
                }
                .width(min: 52, ideal: 58)

                TableColumn("Ch") { row in
                    Text(row.channel, format: .number)
                        .monospacedDigit()
                }
                .width(min: 38, ideal: 46)

                TableColumn("Band") { row in
                    Text(row.band.shortName)
                }
                .width(min: 44, ideal: 52)

                TableColumn("Width") { row in
                    Text(row.channelWidth.megahertz.map { "\($0) MHz" } ?? "—")
                        .monospacedDigit()
                }
                .width(min: 60, ideal: 68)

                TableColumn("Security") { row in
                    Text(row.security.rawValue)
                        .lineLimit(1)
                }
                .width(min: 95, ideal: 118)

                TableColumn("PHY") { row in
                    Text(row.phyMode.rawValue)
                        .lineLimit(1)
                }
                .width(min: 70, ideal: 82)
            }
            .overlay {
                if model.filteredNetworks.isEmpty {
                    ContentUnavailableView(
                        "No Matching Networks",
                        systemImage: "line.3.horizontal.decrease.circle",
                        description: Text("Adjust the search or filters.")
                    )
                }
            }

            Divider()
            SignalLegendView()
        }
        .searchable(text: $model.searchText, placement: .toolbar, prompt: "SSID or BSSID")
    }
}

private struct NetworkFilterBar: View {
    @ObservedObject var model: WiFiViewModel

    var body: some View {
        HStack(spacing: 10) {
            Picker("Band", selection: $model.selectedBand) {
                Text("All Bands").tag(nil as WiFiBand?)
                ForEach(WiFiBand.allCases.filter { $0 != .unknown }) { band in
                    Text(band.rawValue).tag(band as WiFiBand?)
                }
            }

            Picker("Security", selection: $model.selectedSecurity) {
                Text("All Security").tag(nil as SecurityType?)
                ForEach(model.availableSecurityTypes) { security in
                    Text(security.rawValue).tag(security as SecurityType?)
                }
            }

            Picker("Channel", selection: $model.selectedChannel) {
                Text("All Channels").tag(nil as Int?)
                ForEach(model.availableChannels, id: \.self) { channel in
                    Text("Channel \(channel)").tag(channel as Int?)
                }
            }

            Spacer()

            Picker("Sort", selection: $model.sort) {
                ForEach(NetworkSort.allCases) { sort in
                    Text(sort.rawValue).tag(sort)
                }
            }
        }
        .labelsHidden()
        .pickerStyle(.menu)
        .controlSize(.small)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
    }
}

private struct SignalLegendView: View {
    var body: some View {
        HStack(spacing: 14) {
            Text("RSSI")
                .fontWeight(.semibold)
            qualityItem(.excellent, "> -50")
            qualityItem(.good, "-50 to -59")
            qualityItem(.fair, "-60 to -70")
            qualityItem(.weak, "< -70 dBm")
            Divider().frame(height: 14)
            Text("SNR: 40+ excellent · 25–39 good · 15–24 usable · <15 low")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .font(.caption)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(.bar)
    }

    private func qualityItem(_ quality: SignalQuality, _ range: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(quality.color)
                .frame(width: 7, height: 7)
            Text("\(quality.rawValue) \(range)")
                .foregroundStyle(.secondary)
        }
    }
}
