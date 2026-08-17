import SwiftUI

struct NetworkInspectorView: View {
    let network: WiFiNetwork?

    var body: some View {
        Group {
            if let network {
                Form {
                    Section {
                        HStack(spacing: 10) {
                            Image(systemName: network.isConnected ? "wifi.circle.fill" : "wifi")
                                .font(.title2)
                                .foregroundStyle(network.isConnected ? .green : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(network.ssid)
                                    .font(.headline)
                                    .lineLimit(2)
                                Text(network.isConnected ? "Currently connected" : network.quality.rawValue)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    Section("Identity") {
                        detail("BSSID", network.bssid, monospaced: true)
                        detail("Security", network.security.rawValue)
                        detail("PHY", network.phyMode.rawValue)
                    }

                    Section("Radio") {
                        detail("Signal", "\(network.rssi) dBm")
                        detail("Noise", network.noise.map { "\($0) dBm" } ?? "Unavailable")
                        detail("SNR", network.snr.map { "\($0) dB" } ?? "Unavailable")
                        detail("Band", network.band.rawValue)
                        detail("Channel", "\(network.channel)")
                        detail("Width", network.channelWidth.displayName)
                    }
                }
                .formStyle(.grouped)
                .padding(.top, 4)
            } else {
                ContentUnavailableView(
                    "No Network Selected",
                    systemImage: "wifi",
                    description: Text("Select an access point to inspect its details.")
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor).ignoresSafeArea())
    }

    private func detail(_ label: String, _ value: String, monospaced: Bool = false) -> some View {
        LabeledContent(label) {
            Text(value)
                .fontDesign(monospaced ? .monospaced : .default)
                .textSelection(.enabled)
                .multilineTextAlignment(.trailing)
        }
    }
}
