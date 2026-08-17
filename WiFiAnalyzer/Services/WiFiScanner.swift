import CoreWLAN
import Darwin
import Foundation

protocol WiFiScanning: Sendable {
    func scan() async throws -> WiFiScanSnapshot
}

enum WiFiScannerError: LocalizedError, Sendable {
    case scanAlreadyInProgress
    case noInterface
    case wifiDisabled
    case scanFailed(String)

    var errorDescription: String? {
        switch self {
        case .scanAlreadyInProgress:
            "A Wi-Fi scan is already in progress."
        case .noInterface:
            "No Wi-Fi interface is available on this Mac."
        case .wifiDisabled:
            "Wi-Fi is turned off."
        case let .scanFailed(message):
            "The scan could not be completed: \(message)"
        }
    }
}

actor WiFiScanner: WiFiScanning {
    private var isScanning = false
    private let maximumAttempts = 3

    func scan() async throws -> WiFiScanSnapshot {
        guard !isScanning else { throw WiFiScannerError.scanAlreadyInProgress }
        isScanning = true
        defer { isScanning = false }

        try Task.checkCancellation()

        let client = CWWiFiClient.shared()
        let availableInterfaces = client.interfaces() ?? []
        let interface = client.interface()
            ?? availableInterfaces.first(where: { $0.powerOn() })
            ?? availableInterfaces.first

        guard let interface else {
            throw WiFiScannerError.noInterface
        }
        guard interface.powerOn() else {
            throw WiFiScannerError.wifiDisabled
        }

        let connectedBSSID = interface.bssid()?.lowercased()
        let connectedSSID = interface.ssid()
        var lastError: Error?

        for attempt in 1 ... maximumAttempts {
            do {
                let scanned = try interface.scanForNetworks(withSSID: nil)
                try Task.checkCancellation()

                let networks = scanned.map { network in
                    Self.makeNetwork(
                        from: network,
                        connectedBSSID: connectedBSSID,
                        connectedSSID: connectedSSID
                    )
                }
                .sorted { lhs, rhs in
                    if lhs.rssi != rhs.rssi { return lhs.rssi > rhs.rssi }
                    return lhs.ssid.localizedStandardCompare(rhs.ssid) == .orderedAscending
                }

                let supportedChannels = (interface.supportedWLANChannels() ?? [])
                    .map {
                        SupportedChannel(
                            number: $0.channelNumber,
                            band: CoreWLANMapper.band(from: $0)
                        )
                    }
                    .filter { $0.band != .unknown }

                return WiFiScanSnapshot(
                    networks: networks,
                    supportedChannels: Array(Set(supportedChannels)).sorted {
                        ($0.band.sortIndex, $0.number) < ($1.band.sortIndex, $1.number)
                    },
                    interfaceName: interface.interfaceName ?? "Wi-Fi",
                    scannedAt: Date()
                )
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                lastError = error
                guard attempt < maximumAttempts, Self.isTemporaryResourceBusy(error) else {
                    throw WiFiScannerError.scanFailed(error.localizedDescription)
                }

                let delay = UInt64(attempt) * 250_000_000
                try await Task.sleep(nanoseconds: delay)
            }
        }

        throw WiFiScannerError.scanFailed(lastError?.localizedDescription ?? "Unknown error")
    }

    private static func makeNetwork(
        from network: CWNetwork,
        connectedBSSID: String?,
        connectedSSID: String?
    ) -> WiFiNetwork {
        let ssid = network.ssid ?? "Hidden Network"
        let bssid = network.bssid ?? "Unavailable"
        let channel = network.wlanChannel?.channelNumber ?? 0
        let rawNoise = network.noiseMeasurement
        let noise = rawNoise < 0 ? rawNoise : nil
        let isConnected: Bool

        if let connectedBSSID, network.bssid?.lowercased() == connectedBSSID {
            isConnected = true
        } else {
            isConnected = network.bssid == nil && ssid == connectedSSID
        }

        let fallbackID = "\(ssid)-\(channel)-\(network.rssiValue)"
        return WiFiNetwork(
            id: network.bssid?.lowercased() ?? fallbackID,
            ssid: ssid,
            bssid: bssid,
            rssi: network.rssiValue,
            noise: noise,
            channel: channel,
            band: CoreWLANMapper.band(from: network.wlanChannel),
            channelWidth: CoreWLANMapper.width(from: network.wlanChannel),
            security: CoreWLANMapper.security(for: network),
            phyMode: CoreWLANMapper.phyMode(for: network),
            isConnected: isConnected
        )
    }

    private static func isTemporaryResourceBusy(_ error: Error) -> Bool {
        let nsError = error as NSError
        let description = nsError.localizedDescription.lowercased()
        if description.contains("resource busy") || description.contains("temporarily busy") {
            return true
        }
        if nsError.domain == NSPOSIXErrorDomain, nsError.code == Int(EBUSY) {
            return true
        }
        if let underlying = nsError.userInfo[NSUnderlyingErrorKey] as? Error {
            return isTemporaryResourceBusy(underlying)
        }
        return false
    }
}
