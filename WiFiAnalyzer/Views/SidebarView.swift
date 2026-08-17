import SwiftUI

struct SidebarView: View {
    @ObservedObject var model: WiFiViewModel

    var body: some View {
        List(selection: $model.selectedSection) {
            Section("Analyzer") {
                ForEach(AppSection.allCases.filter { $0 != .privacy }) { section in
                    Label {
                        HStack {
                            Text(section.rawValue)
                            Spacer()
                            if section == .networks, !model.networks.isEmpty {
                                Text(model.networks.count, format: .number)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    } icon: {
                        Image(systemName: section.systemImage)
                            .foregroundStyle(.secondary)
                    }
                    .tag(section)
                }
            }

            Section("About") {
                Label(AppSection.privacy.rawValue, systemImage: AppSection.privacy.systemImage)
                    .tag(AppSection.privacy)
            }
        }
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(min: 170, ideal: 200, max: 240)
    }
}
