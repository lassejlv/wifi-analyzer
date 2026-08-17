import Foundation

enum SecurityType: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case open = "Open"
    case wep = "WEP"
    case wpaPersonal = "WPA Personal"
    case wpaMixedPersonal = "WPA/WPA2 Personal"
    case wpa2Personal = "WPA2 Personal"
    case personal = "Personal"
    case dynamicWEP = "Dynamic WEP"
    case wpaEnterprise = "WPA Enterprise"
    case wpaMixedEnterprise = "WPA/WPA2 Enterprise"
    case wpa2Enterprise = "WPA2 Enterprise"
    case enterprise = "Enterprise"
    case wpa3Personal = "WPA3 Personal"
    case wpa3Enterprise = "WPA3 Enterprise"
    case wpa3Transition = "WPA2/WPA3 Personal"
    case owe = "OWE"
    case oweTransition = "OWE Transition"
    case unknown = "Unknown"

    var id: Self { self }
    var isSecured: Bool { self != .open && self != .unknown }
}
