import SwiftUI
import KeyboardShortcuts

@main
struct MindReaderApp: App {
    @StateObject private var appSettingsStore: AppSettingsStore
    @StateObject private var viewModel: MenuBarViewModel

    init() {
        let store = AppSettingsStore()
        let viewModel = MenuBarViewModel(appSettingsStore: store)
        _appSettingsStore = StateObject(wrappedValue: store)
        _viewModel = StateObject(wrappedValue: viewModel)
        IntentBridge.shared.register(viewModel)

        KeyboardShortcuts.onKeyUp(for: .processSelectedFiles) {
            Task { @MainActor in
                viewModel.triggerPrimaryActionFromShortcut()
            }
        }

        KeyboardShortcuts.onKeyUp(for: .stopProcessing) {
            Task { @MainActor in
                viewModel.stopProcessingFromShortcut()
            }
        }
    }

    var body: some Scene {
        MenuBarExtra(
            "MindReader",
            systemImage: "document.badge.gearshape"
        ) {
            MenuBarView(viewModel: viewModel)
                .task { await viewModel.preloadAIModel() }
        }
        .menuBarExtraStyle(.menu)
    }
}
