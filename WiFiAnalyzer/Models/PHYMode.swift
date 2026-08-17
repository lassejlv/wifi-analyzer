import Foundation

enum PHYMode: String, Codable, Hashable, Sendable {
    case wifiA = "802.11a"
    case wifiB = "802.11b"
    case wifiG = "802.11g"
    case wifiN = "Wi-Fi 4"
    case wifiAC = "Wi-Fi 5"
    case wifiAX = "Wi-Fi 6/6E"
    case unknown = "Unknown"
}
