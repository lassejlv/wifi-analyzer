import SwiftUI

struct ContentView: View {
    @ObservedObject var model: WiFiViewModel

    var body: some View {
        NavigationSplitView {
            SidebarView(model: model)
        } detail: {
            Group {
                if model.selectedSection == .privacy {
                    PrivacyView()
                } else {
                    ScannerContentView(model: model)
                }
            }
            .navigationTitle(model.selectedSection.rawValue)
        }
        .inspector(isPresented: $model.isInspectorPresented) {
            NetworkInspectorView(network: model.selectedNetwork)
                .inspectorColumnWidth(min: 250, ideal: 285, max: 340)
        }
        .toolbar {
            ToolbarItem(placement: .status) {
                if let date = model.lastScannedAt {
                    Text("Scanned \(date, format: .dateTime.hour().minute().second())")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            ToolbarItem {
                Menu {
                    ForEach(AutoScanInterval.allCases) { interval in
                        Button {
                            model.setAutoScanInterval(interval)
                        } label: {
                            if model.autoScanInterval == interval {
                                Label(interval.displayName, systemImage: "checkmark")
                            } else {
                                Text(interval.displayName)
                            }
                        }
                    }
                } label: {
                    Label(
                        model.autoScanInterval == .off ? "Auto Scan" : "Auto: \(model.autoScanInterval.rawValue)s",
                        systemImage: "timer"
                    )
                }
                .help("Automatic scanning is off by default")
            }

            ToolbarItem(placement: .primaryAction) {
                if model.isScanning {
                    Button {
                        model.cancelScan()
                    } label: {
                        Label(model.isCancelling ? "Cancelling" : "Stop Scan", systemImage: "stop.fill")
                    }
                    .disabled(model.isCancelling)
                } else {
                    Button {
                        model.refresh()
                    } label: {
                        Label("Scan Now", systemImage: "arrow.clockwise")
                    }
                    .keyboardShortcut("r", modifiers: [.command])
                    .disabled(model.selectedSection == .privacy)
                }
            }

            if model.selectedSection == .networks, model.selectedNetwork != nil {
                ToolbarItem {
                    Button {
                        model.isInspectorPresented.toggle()
                    } label: {
                        Label("Network Details", systemImage: "sidebar.right")
                    }
                }
            }
        }
    }
}

private struct ScannerContentView: View {
    @ObservedObject var model: WiFiViewModel

    var body: some View {
        switch model.state {
        case .permissionRequired:
            ScanStateView.permissionRequired {
                model.requestLocationAuthorization()
            }
        case .permissionDenied:
            ScanStateView.permissionDenied {
                model.openLocationSettings()
            }
        case .permissionRestricted:
            ScanStateView.permissionRestricted
        case .locationServicesDisabled:
            ScanStateView.locationServicesDisabled {
                model.openLocationSettings()
            }
        case .loading:
            ScanStateView.loading
        case .wifiDisabled:
            ScanStateView.wifiDisabled {
                model.refresh()
            }
        case let .error(message):
            ScanStateView.error(message: message) {
                model.refresh()
            }
        case .ready:
            readyContent
        }
    }

    @ViewBuilder
    private var readyContent: some View {
        if model.networks.isEmpty {
            ScanStateView.empty {
                model.refresh()
            }
        } else {
            VStack(spacing: 0) {
                if let error = model.lastScanError {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                        Text(error)
                            .lineLimit(2)
                        Spacer()
                    }
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.bar)
                    Divider()
                }

                switch model.selectedSection {
                case .networks: NetworksView(model: model)
                case .channels: ChannelsView(networks: model.networks)
                case .recommendations:
                    RecommendationsView(recommendations: model.recommendations)
                case .privacy: EmptyView()
                }
            }
        }
    }
}
