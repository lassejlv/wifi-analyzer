import AppKit
import Combine
import Foundation

@MainActor
final class WiFiViewModel: ObservableObject {
    @Published var selectedSection: AppSection = .networks
    @Published var state: ScanState = .loading
    @Published var networks: [WiFiNetwork] = []
    @Published var supportedChannels: [SupportedChannel] = []
    @Published var recommendations: [ChannelRecommendation] = []
    @Published var selectedRowID: String?
    @Published var isInspectorPresented = false
    @Published var isScanning = false
    @Published var isCancelling = false
    @Published var lastScannedAt: Date?
    @Published var interfaceName: String?
    @Published var lastScanError: String?

    @Published var searchText = ""
    @Published var selectedBand: WiFiBand?
    @Published var selectedSecurity: SecurityType?
    @Published var selectedChannel: Int?
    @Published var sort: NetworkSort = .signal
    @Published private(set) var autoScanInterval: AutoScanInterval = .off

    private let scanner: any WiFiScanning
    private let permissionManager: any LocationPermissionProviding
    private var scanTask: Task<Void, Never>?
    private var autoScanTask: Task<Void, Never>?
    private var hasStarted = false

    private var simulatedState: ScanState? {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--simulate-permission-denied") {
            return .permissionDenied
        }
        if ProcessInfo.processInfo.arguments.contains("--simulate-wifi-disabled") {
            return .wifiDisabled
        }
        #endif
        return nil
    }

    init(
        scanner: any WiFiScanning = WiFiScanner(),
        permissionManager: any LocationPermissionProviding = LocationPermissionManager()
    ) {
        self.scanner = scanner
        self.permissionManager = permissionManager
        permissionManager.onStatusChange = { [weak self] status in
            self?.handleAuthorization(status)
        }
    }

    var filteredNetworks: [WiFiNetwork] {
        networks.filter { network in
            let matchesSearch = searchText.isEmpty
                || network.ssid.localizedCaseInsensitiveContains(searchText)
                || network.bssid.localizedCaseInsensitiveContains(searchText)
            let matchesBand = selectedBand == nil || network.band == selectedBand
            let matchesSecurity = selectedSecurity == nil || network.security == selectedSecurity
            let matchesChannel = selectedChannel == nil || network.channel == selectedChannel
            return matchesSearch && matchesBand && matchesSecurity && matchesChannel
        }
    }

    var tableRows: [NetworkTableRow] {
        let groups = NetworkGrouping.group(filteredNetworks)
        let sortedGroups = groups.sorted { lhs, rhs in
            switch sort {
            case .signal:
                return lhs.representative.rssi > rhs.representative.rssi
            case .channel:
                if lhs.representative.channel != rhs.representative.channel {
                    return lhs.representative.channel < rhs.representative.channel
                }
                return lhs.ssid.localizedStandardCompare(rhs.ssid) == .orderedAscending
            case .ssid:
                return lhs.ssid.localizedStandardCompare(rhs.ssid) == .orderedAscending
            case .band:
                if lhs.representative.band.sortIndex != rhs.representative.band.sortIndex {
                    return lhs.representative.band.sortIndex < rhs.representative.band.sortIndex
                }
                return lhs.representative.channel < rhs.representative.channel
            }
        }
        return NetworkTableRow.rows(from: sortedGroups)
    }

    var selectedNetwork: WiFiNetwork? {
        guard let selectedRowID else { return nil }
        for row in tableRows {
            if row.id == selectedRowID { return row.network }
            if let child = row.children?.first(where: { $0.id == selectedRowID }) {
                return child.network
            }
        }
        return nil
    }

    var availableChannels: [Int] {
        Array(Set(networks.map(\.channel))).filter { $0 > 0 }.sorted()
    }

    var availableSecurityTypes: [SecurityType] {
        let detected = Set(networks.map(\.security))
        return SecurityType.allCases.filter(detected.contains)
    }

    func start() {
        guard !hasStarted else { return }
        hasStarted = true

        if let simulatedState {
            state = simulatedState
            return
        }

        handleAuthorization(permissionManager.status)
    }

    func requestLocationAuthorization() {
        permissionManager.requestAuthorization()
    }

    func refresh() {
        if let simulatedState {
            state = simulatedState
            return
        }

        guard scanTask == nil, permissionManager.status == .authorized else {
            if permissionManager.status != .authorized {
                handleAuthorization(permissionManager.status)
            }
            return
        }

        isScanning = true
        isCancelling = false
        lastScanError = nil
        if networks.isEmpty { state = .loading }

        let scanner = scanner
        scanTask = Task { [weak self] in
            guard let self else { return }
            defer {
                self.isScanning = false
                self.isCancelling = false
                self.scanTask = nil
            }

            do {
                let snapshot = try await scanner.scan()
                try Task.checkCancellation()
                self.apply(snapshot)
            } catch is CancellationError {
                if self.networks.isEmpty { self.state = .ready }
            } catch WiFiScannerError.wifiDisabled {
                self.networks = []
                self.supportedChannels = []
                self.recommendations = []
                self.state = .wifiDisabled
            } catch {
                let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                if self.networks.isEmpty {
                    self.state = .error(message)
                } else {
                    self.lastScanError = message
                    self.state = .ready
                }
            }
        }
    }

    func cancelScan() {
        guard let scanTask else { return }
        isCancelling = true
        scanTask.cancel()
    }

    func setAutoScanInterval(_ interval: AutoScanInterval) {
        autoScanInterval = interval
        autoScanTask?.cancel()
        autoScanTask = nil
        guard interval != .off else { return }

        autoScanTask = Task { [weak self] in
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: UInt64(interval.rawValue) * 1_000_000_000)
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                self?.refresh()
            }
        }
    }

    func selectNetwork(_ rowID: String?) {
        selectedRowID = rowID
        if selectedNetwork != nil {
            isInspectorPresented = true
        }
    }

    func openLocationSettings() {
        guard let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices"
        ) else { return }
        NSWorkspace.shared.open(url)
    }

    private func handleAuthorization(_ authorization: LocationAuthorizationState) {
        if let simulatedState {
            state = simulatedState
            return
        }

        if let resolvedState = ScanStateResolver.state(for: authorization) {
            cancelScan()
            networks = []
            supportedChannels = []
            recommendations = []
            state = resolvedState
            return
        }
        refresh()
    }

    private func apply(_ snapshot: WiFiScanSnapshot) {
        networks = snapshot.networks
        supportedChannels = snapshot.supportedChannels
        interfaceName = snapshot.interfaceName
        lastScannedAt = snapshot.scannedAt
        recommendations = ChannelAnalyzer.recommendations(
            networks: snapshot.networks,
            supportedChannels: snapshot.supportedChannels
        )
        state = .ready

        if selectedRowID != nil, selectedNetwork == nil {
            self.selectedRowID = nil
            isInspectorPresented = false
        }
    }
}
