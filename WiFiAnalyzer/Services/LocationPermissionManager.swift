import CoreLocation
import Foundation

@MainActor
protocol LocationPermissionProviding: AnyObject {
    var status: LocationAuthorizationState { get }
    var onStatusChange: ((LocationAuthorizationState) -> Void)? { get set }
    func requestAuthorization()
}

@MainActor
final class LocationPermissionManager: NSObject, LocationPermissionProviding, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    var onStatusChange: ((LocationAuthorizationState) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
    }

    var status: LocationAuthorizationState {
        guard CLLocationManager.locationServicesEnabled() else {
            return .servicesDisabled
        }

        return switch manager.authorizationStatus {
        case .notDetermined: LocationAuthorizationState.notDetermined
        case .authorizedWhenInUse, .authorizedAlways: LocationAuthorizationState.authorized
        case .denied: LocationAuthorizationState.denied
        case .restricted: LocationAuthorizationState.restricted
        @unknown default: LocationAuthorizationState.denied
        }
    }

    func requestAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            onStatusChange?(status)
        }
    }
}
