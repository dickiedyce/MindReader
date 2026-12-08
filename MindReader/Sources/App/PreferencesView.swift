import AppKit
import SwiftUI
import KeyboardShortcuts
import HouseStyle

struct PreferencesView: View {
    enum Tab: String, SettingsPane {
        case general
        case aiModel
        case privacy

        var id: Tab { self }

        var title: String {
            switch self {
            case .general: return "General"
            case .aiModel: return "AI Model"
            case .privacy: return "Privacy"
            }
        }

        var symbolName: String {
            switch self {
            case .general: return "gearshape"
            case .aiModel: return "brain"
            case .privacy: return "lock.shield"
            }
        }
    }

    @ObservedObject var appSettingsStore: AppSettingsStore
    @ObservedObject var aiModelStore: AIModelStore
    @StateObject private var finderPermission = FinderAutomationPermission()

    var body: some View {
        SettingsContainer(initialPane: Tab.general) { pane in
            switch pane {
            case .general:
                generalTab
            case .aiModel:
                aiModelTab
            case .privacy:
                privacyTab
            }
        }
        .onAppear { finderPermission.refresh() }
    }

    // MARK: - General

    @ViewBuilder
    private var generalTab: some View {
        SettingsCard(title: "Output Folder", subtitle: "Where renamed files are moved") {
            FolderPicker(
                "Destination",
                caption: "Leave empty to rename files in place.",
                path: Binding(
                    get: { appSettingsStore.settings.outputDirectoryPath },
                    set: { newValue in
                        appSettingsStore.update { $0.outputDirectoryPath = newValue }
                    }
                )
            )
        }

        SettingsCard(title: "Finder Integration", subtitle: "Add searchable metadata to renamed files") {
            ToggleField(
                "Apply Finder tags",
                caption: "Adds the generated date, entity, and description as Finder tags on each renamed file, so you can find it later from Finder’s Tags sidebar.",
                isOn: Binding(
                    get: { appSettingsStore.settings.enableFinderTags },
                    set: { value in appSettingsStore.update { $0.enableFinderTags = value } }
                )
            )
            ToggleField(
                "Apply Finder comments",
                caption: "Writes the proposed metadata into the file’s Finder Comments field (visible in Get Info), keeping the original text available for reference.",
                isOn: Binding(
                    get: { appSettingsStore.settings.enableFinderComments },
                    set: { value in appSettingsStore.update { $0.enableFinderComments = value } }
                )
            )
        }

        SettingsCard(title: "Global Keyboard Shortcuts", subtitle: "Work even when the menu is closed") {
            ShortcutRow("Process Finder selection", recorder: AnyView(
                KeyboardShortcuts.Recorder("", name: .processSelectedFiles)
            ))
            ShortcutRow("Stop processing", recorder: AnyView(
                KeyboardShortcuts.Recorder("", name: .stopProcessing)
            ))
        }
    }

    // MARK: - AI Model

    @ViewBuilder
    private var aiModelTab: some View {
        SettingsCard(title: "Model Selection", subtitle: "Choose the local model used for naming") {
            ForEach(ModelCatalog.all) { model in
                Button {
                    aiModelStore.selectedModel = model
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: aiModelStore.selectedModel == model
                              ? "largecircle.fill.circle"
                              : "circle")
                        VStack(alignment: .leading, spacing: HouseStyle.titleSubtitleSpacing) {
                            Text(model.displayName)
                                .font(HouseStyle.rowLabelFont)
                            Text(model.ramHint)
                                .font(HouseStyle.captionFont)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }

        SettingsCard(title: "Model Status", subtitle: "Load and manage the selected model") {
            SettingsRow("Status") {
                HStack(spacing: 6) {
                    lifecycleStatusView
                    Spacer()
                    lifecycleActionButton
                }
            }
        }

        SettingsCard(title: "About", subtitle: nil) {
            SettingsText(
                "On-device processing",
                caption: "All AI processing happens on-device. No file content is sent to external servers."
            )
        }
    }

    @ViewBuilder
    private var lifecycleStatusView: some View {
        switch aiModelStore.lifecycleState {
        case .idle:
            Text("No model loaded")
                .font(HouseStyle.captionFont)
                .foregroundStyle(.secondary)
        case .downloading(let progress):
            ProgressView(value: progress)
                .frame(maxWidth: 200)
        case .loading:
            HStack(spacing: 6) {
                ProgressView()
                    .controlSize(.small)
                Text("Loading...")
                    .font(HouseStyle.captionFont)
                    .foregroundStyle(.secondary)
            }
        case .ready:
            Label("Model ready", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .error(let message):
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
        }
    }

    @ViewBuilder
    private var lifecycleActionButton: some View {
        switch aiModelStore.lifecycleState {
        case .idle, .error:
            Button("Load Model") {
                Task { await aiModelStore.load() }
            }
            .buttonStyle(.borderedProminent)
        case .ready:
            Button("Unload") {
                Task { await aiModelStore.unload() }
            }
        case .loading, .downloading:
            ProgressView()
                .controlSize(.small)
        }
    }

    // MARK: - Privacy

    @ViewBuilder
    private var privacyTab: some View {
        SettingsCard(title: "Permissions", subtitle: "Grant access so MindReader can read your Finder selection") {
            SettingsRow(
                "Finder Automation",
                caption: finderPermissionStatusLabel
            ) {
                if finderPermission.status == .notDetermined || finderPermission.status == .unknown {
                    Button("Request Access") { finderPermission.request() }
                } else {
                    Button("Open Privacy & Security Settings") {
                        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation") else {
                            return
                        }
                        NSWorkspace.shared.open(url)
                    }
                }
            }
        }

        SettingsCard(title: "Data Privacy", subtitle: "Local-first by default") {
            SettingsText(
                "Local processing",
                caption: "MindReader processes files locally by default. No file content is sent remotely unless explicitly configured."
            )
        }
    }

    private var finderPermissionStatusLabel: String {
        switch finderPermission.status {
        case .unknown:       return "Checking…"
        case .notDetermined: return "Not requested"
        case .granted:       return "Access granted"
        case .denied:        return "Access denied"
        }
    }
}