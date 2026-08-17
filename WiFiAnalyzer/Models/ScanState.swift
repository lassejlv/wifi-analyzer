import Foundation

enum LocationAuthorizationState: Equatable, Sendable {
    case notDetermined
    case authorized
    case denied
    case restricted
    case servicesDisabled
}

enum ScanState: Equatable {
    case permissionRequired
    case permissionDenied
    case permissionRestricted
    case locationServicesDisabled
    case loading
    case ready
    case wifiDisabled
    case error(String)
}

enum ScanStateResolver {
    static func state(for authorization: LocationAuthorizationState) -> ScanState? {
        switch authorization {
        case .notDetermined: .permissionRequired
        case .authorized: nil
        case .denied: .permissionDenied
        case .restricted: .permissionRestricted
        case .servicesDisabled: .locationServicesDisabled
        }
    }
}
