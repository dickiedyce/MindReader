import AppKit
import Foundation
@preconcurrency import QuickLookUI

/// Shows an in-process Quick Look preview for a set of file URLs using
/// `QLPreviewPanel`, replacing the previous out-of-process `/usr/bin/qlmanage`
/// subprocess. The panel participates in the app's own window lifecycle.
///
/// This controller drives the shared panel directly: it assigns itself as the
/// panel's `dataSource`/`delegate`, loads the items, and orders the panel front.
/// `NSURL` conforms to `QLPreviewItem`, so file URLs are passed straight through.
@MainActor
final class QuickLookPreviewController: NSObject, QLPreviewPanelDataSource, QLPreviewPanelDelegate {
    static let shared = QuickLookPreviewController()

    private var previewURLs: [URL] = []

    /// Presents the shared Quick Look panel previewing `urls`.
    /// No-op when `urls` is empty.
    func preview(urls: [URL]) {
        guard !urls.isEmpty else { return }
        previewURLs = urls

        guard let panel = QLPreviewPanel.shared() else { return }

        panel.dataSource = self
        panel.delegate = self
        panel.reloadData()
        panel.currentPreviewItemIndex = 0
        panel.makeKeyAndOrderFront(nil)
    }

    /// Closes the preview panel if it is showing our items.
    func close() {
        guard let panel = QLPreviewPanel.shared(), panel.isVisible else { return }
        panel.orderOut(nil)
    }

    /// Whether the panel is currently showing a preview we own.
    var isPreviewing: Bool {
        QLPreviewPanel.shared()?.isVisible == true && !previewURLs.isEmpty
    }

    // MARK: - QLPreviewPanelDataSource

    nonisolated func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int {
        MainActor.assumeIsolated { previewURLs.count }
    }

    nonisolated func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> QLPreviewItem! {
        MainActor.assumeIsolated {
            guard previewURLs.indices.contains(index) else { return nil }
            return previewURLs[index] as NSURL
        }
    }

    // MARK: - QLPreviewPanel controller hooks (NSObject category in QuickLookUI)

    nonisolated override func acceptsPreviewPanelControl(_ panel: QLPreviewPanel!) -> Bool {
        true
    }

    nonisolated override func beginPreviewPanelControl(_ panel: QLPreviewPanel!) {
        MainActor.assumeIsolated {
            panel.dataSource = self
            panel.delegate = self
        }
    }

    nonisolated override func endPreviewPanelControl(_ panel: QLPreviewPanel!) {
        MainActor.assumeIsolated {
            panel.dataSource = nil
            panel.delegate = nil
        }
    }
}
