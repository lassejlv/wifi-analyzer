import SwiftUI

struct ScanStateView: View {
    let icon: String
    let title: String
    let message: String
    let buttonTitle: String?
    let action: (() -> Void)?
    var showsProgress = false

    var body: some View {
        VStack(spacing: 14) {
            if showsProgress {
                ProgressView()
                    .controlSize(.large)
            } else {
                Image(systemName: icon)
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(.secondary)
            }
            Text(title)
                .font(.title3.weight(.semibold))
            Text(message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 520)
            if let buttonTitle, let action {
                Button(buttonTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    static func permissionRequired(action: @escaping () -> Void) -> Self {
        Self(
            icon: "location.slash",
            title: "Allow Wi-Fi Identifiers",
            message: "macOS uses Location Services permission to reveal nearby SSIDs and BSSIDs. WiFi Analyzer does not determine your physical location, never requests location updates, and does not store or transmit location data.",
            buttonTitle: "Continue",
            action: action
        )
    }

    static func permissionDenied(action: @escaping () -> Void) -> Self {
        Self(
            icon: "location.slash.fill",
            title: "Location Permission Denied",
            message: "Wi-Fi scans cannot show nearby network identifiers without this macOS permission. Enable WiFi Analyzer under Privacy & Security > Location Services.",
            buttonTitle: "Open Location Settings",
            action: action
        )
    }

    static var permissionRestricted: Self {
        Self(
            icon: "lock.fill",
            title: "Location Permission Restricted",
            message: "A system policy prevents this Mac from granting the permission needed to reveal Wi-Fi identifiers.",
            buttonTitle: nil,
            action: nil
        )
    }

    static func locationServicesDisabled(action: @escaping () -> Void) -> Self {
        Self(
            icon: "location.slash.fill",
            title: "Location Services Are Off",
            message: "macOS requires Location Services to reveal nearby Wi-Fi names and identifiers. The app never requests or stores a physical location.",
            buttonTitle: "Open Location Settings",
            action: action
        )
    }

    static var loading: Self {
        Self(
            icon: "wifi",
            title: "Scanning Nearby Networks",
            message: "This normally takes a few seconds.",
            buttonTitle: nil,
            action: nil,
            showsProgress: true
        )
    }

    static func wifiDisabled(action: @escaping () -> Void) -> Self {
        Self(
            icon: "wifi.slash",
            title: "Wi-Fi Is Turned Off",
            message: "Turn Wi-Fi on in Control Center, then try the scan again.",
            buttonTitle: "Try Again",
            action: action
        )
    }

    static func error(message: String, action: @escaping () -> Void) -> Self {
        Self(
            icon: "exclamationmark.triangle",
            title: "Scan Failed",
            message: message,
            buttonTitle: "Try Again",
            action: action
        )
    }

    static func empty(action: @escaping () -> Void) -> Self {
        Self(
            icon: "wifi.exclamationmark",
            title: "No Networks Detected",
            message: "No nearby access points were returned. Move closer to a network or scan again.",
            buttonTitle: "Scan Again",
            action: action
        )
    }
}
