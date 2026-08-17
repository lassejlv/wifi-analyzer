import CoreWLAN
import Foundation

enum CoreWLANMapper {
    static func band(from channel: CWChannel?) -> WiFiBand {
        guard let channel else { return .unknown }
        switch channel.channelBand.rawValue {
        case 1: return .twoPointFour
        case 2: return .five
        case 3: return .six
        default: return .unknown
        }
    }

    static func width(from channel: CWChannel?) -> ChannelWidth {
        guard let channel else { return .unknown }
        return ChannelWidth(coreWLANValue: channel.channelWidth.rawValue)
    }

    static func security(for network: CWNetwork) -> SecurityType {
        let orderedTypes: [(Int, SecurityType)] = [
            (12, .wpa3Enterprise),
            (13, .wpa3Transition),
            (11, .wpa3Personal),
            (15, .oweTransition),
            (14, .owe),
            (8, .wpaMixedEnterprise),
            (3, .wpaMixedPersonal),
            (9, .wpa2Enterprise),
            (4, .wpa2Personal),
            (7, .wpaEnterprise),
            (2, .wpaPersonal),
            (10, .enterprise),
            (5, .personal),
            (6, .dynamicWEP),
            (1, .wep),
            (0, .open),
        ]

        for (rawValue, securityType) in orderedTypes {
            if let security = CWSecurity(rawValue: rawValue), network.supportsSecurity(security) {
                return securityType
            }
        }
        return .unknown
    }

    static func phyMode(for network: CWNetwork) -> PHYMode {
        let orderedModes: [(Int, PHYMode)] = [
            (6, .wifiAX),
            (5, .wifiAC),
            (4, .wifiN),
            (3, .wifiG),
            (1, .wifiA),
            (2, .wifiB),
        ]

        for (rawValue, mode) in orderedModes {
            if let phyMode = CWPHYMode(rawValue: rawValue), network.supportsPHYMode(phyMode) {
                return mode
            }
        }
        return .unknown
    }
}
