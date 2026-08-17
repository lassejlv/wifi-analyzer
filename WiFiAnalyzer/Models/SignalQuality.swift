import Foundation

enum SignalQuality: String, CaseIterable, Sendable {
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"
    case weak = "Weak"

    init(rssi: Int) {
        switch rssi {
        case (-49)...: self = .excellent
        case -59 ... -50: self = .good
        case -70 ... -60: self = .fair
        default: self = .weak
        }
    }
}
