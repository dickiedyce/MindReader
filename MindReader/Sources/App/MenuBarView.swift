import SwiftUI

struct MenuBarView: View {
    @ObservedObject var viewModel: MenuBarViewModel

    var body: some View {
        Group {
            Text("MindReader")
            Text(viewModel.statusText)

            Divider()

            Button(viewModel.primaryActionTitle) {
                viewModel.triggerPrimaryAction()
            }
            .disabled(!viewModel.canStartProcessing)

            Button(viewModel.secondaryActionTitle) {
                viewModel.stopProcessing()
            }
            .disabled(!viewModel.canStopProcessing)

            if viewModel.canApplyRenames {
                Button("Apply \(viewModel.lastProposals.count) Rename(s)") {
                    Task { await viewModel.applyRenames() }
                }
            }

            if viewModel.canRevertRenames {
                Button("Revert \(viewModel.lastRecords.count) Rename(s)") {
                    Task { await viewModel.revertRenames() }
                }
            }

            if !viewModel.lastProposals.isEmpty {
                Divider()
                Section("Proposed") {
                    ForEach(viewModel.lastProposals, id: \.originalURL) { proposal in
                        Text("\(proposal.originalURL.lastPathComponent) → \(proposal.proposedFilename)")
                    }
                }
            }

            Divider()

            Button("Open Rename Window...") {
                viewModel.openRenameQueueWindow()
            }

            Button("About MindReader") {
                viewModel.openAbout()
            }

            Button("Settings…") {
                viewModel.openPreferences()
            }
            .keyboardShortcut(",")

            Divider()

            Button("Quit MindReader") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}