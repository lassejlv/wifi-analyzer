import SwiftUI

struct PrivacyView: View {
    var body: some View {
        Form {
            Section {
                Label {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Private by design")
                            .font(.headline)
                        Text("WiFi Analyzer has no accounts, analytics, advertising, cloud services, or internet requests.")
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "hand.raised.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
            }

            Section("Data Handling") {
                privacyRow("Scans remain entirely on this Mac", icon: "laptopcomputer")
                privacyRow("No analytics or telemetry is collected", icon: "chart.bar.xaxis")
                privacyRow("No Wi-Fi credentials are accessed", icon: "key.slash")
                privacyRow("No location data is stored or transmitted", icon: "location.slash")
            }

            Section("Why Location Permission Is Needed") {
                Text("Modern macOS treats nearby Wi-Fi names (SSIDs) and hardware identifiers (BSSIDs) as location-sensitive information. CoreWLAN only reveals them after Location Services authorization. The app requests authorization but never starts location updates or asks CoreLocation for a physical position.")
                    .foregroundStyle(.secondary)
            }

            Section("Scanning") {
                Text("Scans happen only when you click Scan Now or enable an automatic interval. Automatic scanning is off by default and stops when the app exits.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding(.horizontal, 16)
        .frame(maxWidth: 760)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func privacyRow(_ text: String, icon: String) -> some View {
        Label(text, systemImage: icon)
    }
}
