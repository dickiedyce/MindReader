import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let processSelectedFiles = Self(
        "processSelectedFiles",
        default: .init(.p, modifiers: [.command, .option])
    )
    static let stopProcessing = Self(
        "stopProcessing",
        default: .init(.period, modifiers: [.command, .option])
    )
}