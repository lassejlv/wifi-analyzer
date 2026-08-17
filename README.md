<p align="center">
  <img src="Artwork/AppIcon-master.png" width="152" alt="WiFi Analyzer app icon">
</p>

<h1 align="center">WiFi Analyzer</h1>

<p align="center">
  A lightweight, private, native Wi-Fi analyzer for macOS.
</p>

<p align="center">
  Swift 6 · SwiftUI · CoreWLAN · Swift Charts · macOS 14+
</p>

WiFi Analyzer scans nearby access points and turns CoreWLAN data into a compact
network table, channel visualizations, and practical channel estimates. It is
designed to stay fast, local, and honest about what macOS can—and cannot—measure.

## Highlights

- Sortable, searchable table of nearby SSIDs and individual BSSIDs
- Signal strength, noise when available, calculated SNR, channel, band, width,
  security, PHY mode, and connected-network status
- Grouped access points without hiding per-BSSID details
- Native channel graphs for 2.4, 5, and 6 GHz
- Estimated channel recommendations with a plain-language explanation
- Manual refresh and optional 2, 5, or 10-second automatic scanning
- Explicit permission-denied, Wi-Fi-disabled, loading, empty, and error states
- Native light and dark mode support

## Privacy by design

WiFi Analyzer has no accounts, analytics, telemetry, ads, cloud services, or
background daemon. Scans remain on the Mac, and the app does not access Wi-Fi
passwords or make network requests.

macOS requires Location Services permission before CoreWLAN can reveal nearby
Wi-Fi names and identifiers. WiFi Analyzer does **not** determine, store, or
transmit your physical location. The app requests only the permission needed to
show the scan results.

## Requirements

- macOS 14 Sonoma or newer
- Xcode 16 or newer with Swift 6 support
- A Mac with an available Wi-Fi interface

Scanning must be tested on real Mac hardware. Results can be limited by the
current Location Services authorization and macOS privacy policy.

## Build and run

Clone the repository and run the helper script:

```bash
git clone https://github.com/lassejlv/wifi-analyzer.git
cd wifi-analyzer
./script/build_and_run.sh
```

Or open `WiFiAnalyzer.xcodeproj` in Xcode and run the `WiFiAnalyzer` scheme.

The checked-in Xcode project is ready to use. If you edit `project.yml`,
regenerate it with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
xcodegen generate --spec project.yml
```

## Tests

```bash
xcodebuild test \
  -project WiFiAnalyzer.xcodeproj \
  -scheme WiFiAnalyzer \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath DerivedData
```

The unit tests cover frequency-band detection, channel-width mapping, RSSI
quality labels, SNR calculation, congestion scoring, explicit error-state
resolution, and grouping multiple BSSIDs under one SSID.

## Create a DMG

Create a locally signed drag-to-Applications disk image:

```bash
./script/create_dmg.sh
```

The result is written to `dist/WiFi-Analyzer.dmg`. The script verifies both the
app signature and the disk-image checksum.

For a public release, provide a Developer ID Application identity and a stored
`notarytool` keychain profile:

```bash
DEVELOPER_ID_APPLICATION='Developer ID Application: Your Name (TEAMID)' \
NOTARYTOOL_PROFILE='wifi-analyzer-notary' \
./script/create_dmg.sh
```

That path signs the app and DMG, submits the image to Apple's notary service,
and staples and validates the notarization ticket.

## Architecture

```text
WiFiAnalyzer/
├── Models/       Immutable scan and channel models
├── Services/     CoreWLAN scanning, permission handling, and channel scoring
├── ViewModels/   Main-actor application state and scan coordination
└── Views/        Small SwiftUI views for networks, channels, and recommendations
```

`WiFiScanner` is an actor, so CoreWLAN scans stay off the main actor. Scans are
cancellable, do not overlap, and use a bounded retry with backoff for temporary
CoreWLAN resource-busy failures. `WiFiViewModel` owns UI state on the main actor,
while channel analysis and location authorization remain separate services.

## CoreWLAN limitations

- A scan represents detected Wi-Fi access points, not every source of radio
  interference.
- Noise values are not available for every access point, so SNR may be absent.
- Channel recommendations are estimates based only on detected overlap, signal
  strength, and channel width.
- Hidden SSIDs, scan frequency, and visible identifiers are controlled by
  CoreWLAN, the Wi-Fi hardware, and macOS privacy restrictions.
- The app cannot configure the router or change its channel for you.

The project uses only public Apple frameworks and has no third-party runtime
dependencies.
