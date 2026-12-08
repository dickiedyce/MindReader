import Foundation
import AppKit

protocol FinderSelectionProviding {
    func selectedFileURLs() throws -> [URL]
}

enum FinderSelectionError: Error {
    case appleScriptFailed
    case invalidResult
    case automationDenied
}

struct FinderSelectionProvider: FinderSelectionProviding {
    func selectedFileURLs() throws -> [URL] {
        let scriptSource = """
        tell application "Finder"
            set selectedItems to selection as alias list
            set selectedPaths to {}
            repeat with selectedItem in selectedItems
                set end of selectedPaths to POSIX path of (selectedItem as alias)
            end repeat
            return selectedPaths
        end tell
        """

        var errorInfo: NSDictionary?
        guard let script = NSAppleScript(source: scriptSource) else {
            throw FinderSelectionError.appleScriptFailed
        }

        let output = script.executeAndReturnError(&errorInfo)
        if let errorInfo {
            // On macOS 27 a denied Automation permission surfaces here as an
            // AppleScript error (errAEEventNotPermitted / -1743) rather than a
            // thrown NSAppleScript compile error. Surface it distinctly so the
            // UI can point the user at System Settings > Privacy & Security >
            // Automation instead of showing a generic failure.
            let number = errorInfo[NSAppleScript.errorNumber] as? Int
            if number == Int(errAEEventNotPermitted) {
                throw FinderSelectionError.automationDenied
            }
            throw FinderSelectionError.appleScriptFailed
        }

        guard let descriptors = output.coerce(toDescriptorType: typeAEList) else {
            throw FinderSelectionError.invalidResult
        }

        var urls: [URL] = []
        for index in 1...descriptors.numberOfItems {
            guard let item = descriptors.atIndex(index)?.stringValue else { continue }
            urls.append(URL(fileURLWithPath: item))
        }

        return urls
    }
}
