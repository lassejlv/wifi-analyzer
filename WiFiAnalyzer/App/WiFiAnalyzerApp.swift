import SwiftUI

@main
struct WiFiAnalyzerApp: App {
    @StateObject private var model = WiFiViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
                .frame(minWidth: 1_040, minHeight: 620)
                .task { model.start() }
        }
        .defaultSize(width: 1_180, height: 760)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Scan Now") {
                    model.refresh()
                }
                .keyboardShortcut("r", modifiers: [.command])
                .disabled(model.isScanning)
            }
        }
    }
}
