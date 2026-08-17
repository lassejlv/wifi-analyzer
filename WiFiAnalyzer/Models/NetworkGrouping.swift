import Foundation

struct WiFiNetworkGroup: Identifiable, Hashable, Sendable {
    let id: String
    let ssid: String
    let accessPoints: [WiFiNetwork]

    var representative: WiFiNetwork {
        accessPoints.max { $0.rssi < $1.rssi }!
    }

    var isExpandedGroup: Bool { accessPoints.count > 1 }
}

enum NetworkGrouping {
    static func group(_ networks: [WiFiNetwork]) -> [WiFiNetworkGroup] {
        Dictionary(grouping: networks, by: \.groupingKey)
            .map { key, accessPoints in
                WiFiNetworkGroup(
                    id: key,
                    ssid: accessPoints.first?.ssid ?? "Hidden Network",
                    accessPoints: accessPoints.sorted { $0.rssi > $1.rssi }
                )
            }
    }
}

struct NetworkTableRow: Identifiable, Hashable {
    let id: String
    let network: WiFiNetwork
    let accessPointCount: Int
    let children: [NetworkTableRow]?

    var ssid: String { network.ssid }
    var bssid: String { accessPointCount > 1 ? "\(accessPointCount) access points" : network.bssid }
    var rssi: Int { network.rssi }
    var noise: Int? { network.noise }
    var snr: Int? { network.snr }
    var channel: Int { network.channel }
    var band: WiFiBand { network.band }
    var channelWidth: ChannelWidth { network.channelWidth }
    var security: SecurityType { network.security }
    var phyMode: PHYMode { network.phyMode }
    var isConnected: Bool { network.isConnected }

    static func rows(from groups: [WiFiNetworkGroup]) -> [NetworkTableRow] {
        groups.map { group in
            let childRows = group.isExpandedGroup
                ? group.accessPoints.map {
                    NetworkTableRow(
                        id: "ap:\($0.id)",
                        network: $0,
                        accessPointCount: 1,
                        children: nil
                    )
                }
                : nil

            return NetworkTableRow(
                id: group.isExpandedGroup ? "group:\(group.id)" : "ap:\(group.representative.id)",
                network: group.representative,
                accessPointCount: group.accessPoints.count,
                children: childRows
            )
        }
    }
}
