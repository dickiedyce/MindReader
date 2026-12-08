import Foundation
import AppIntents

/// A process-wide bridge that lets App Intents reach the live `MenuBarViewModel`.
///
/// The menu bar view model is owned by `MindReaderApp`'s scene; App Intents are
/// created independently of the SwiftUI scene, so the app registers its view
/// model here at launch and intents resolve it through `shared`.
@MainActor
final class IntentBridge {
    static let shared = IntentBridge()

    private(set) weak var menuBarViewModel: MenuBarViewModel?

    func register(_ viewModel: MenuBarViewModel) {
        menuBarViewModel = viewModel
    }
}

/// Triggers MindReader's primary action: read the current Finder selection and
/// prepare rename proposals. Exposed to Shortcuts and Siri.
struct ProcessFinderSelectionIntent: AppIntent {
    static var title: LocalizedStringResource { "Process Finder Selection" }
    static var description: IntentDescription {
        IntentDescription(
            "Reads the files currently selected in Finder and prepares rename proposals.",
            categoryName: "Renaming"
        )
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let viewModel = IntentBridge.shared.menuBarViewModel else {
            return .result(dialog: "MindReader isn't running.")
        }

        viewModel.triggerPrimaryAction()
        return .result(dialog: "Processing the Finder selection.")
    }
}

/// Registers MindReader's intents with the system, including an app shortcut
/// phrase so users can invoke Finder-selection processing from Siri/Shortcuts.
struct MindReaderShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ProcessFinderSelectionIntent(),
            phrases: [
                "Process my selection in \(.applicationName)",
                "Rename the files I selected in \(.applicationName)",
                "Process Finder selection in \(.applicationName)"
            ],
            shortTitle: "Process Finder Selection",
            systemImageName: "wand.and.rays"
        )
    }
}
