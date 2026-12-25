import AppKit

@MainActor
enum Permission: CaseIterable {
    case screenCapture, accessibility

    static func firstMissing(for settings: BarSettings) -> Permission? {
        allCases.first { !$0.isGranted && ($0 != .screenCapture || settings.showsPreviews) }
    }

    // DESIGN: macOS shows only one permission dialog at a time and applies grants on launch, so each step relaunches.
    func requestAndRelaunch() -> Never {
        request()
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?\(settingsPane)")!)
        let alert = NSAlert()
        alert.messageText = "SpacesBar braucht „\(title)“"
        alert.informativeText = "Bitte SpacesBar in den geöffneten Einstellungen einschalten und danach auf „Weiter“ klicken."
        alert.addButton(withTitle: "Weiter")
        alert.addButton(withTitle: "Beenden")
        if self == .screenCapture { alert.addButton(withTitle: "Nur Nummern anzeigen") }
        NSApp.activate()
        let choice = alert.runModal()
        if choice == .alertThirdButtonReturn {
            var settings = BarSettings.load()
            settings.showsPreviews = false
            settings.save()
        }
        if choice != .alertSecondButtonReturn {
            try! Process.run(URL(filePath: "/usr/bin/open"), arguments: ["-n", Bundle.main.bundlePath]).waitUntilExit()
        }
        exit(0)
    }

    private var isGranted: Bool {
        switch self {
        case .screenCapture: CGPreflightScreenCaptureAccess()
        case .accessibility: AXIsProcessTrusted()
        }
    }

    private var title: String {
        switch self {
        case .screenCapture: "Bildschirmaufnahme"
        case .accessibility: "Bedienungshilfen"
        }
    }

    private var settingsPane: String {
        switch self {
        case .screenCapture: "Privacy_ScreenCapture"
        case .accessibility: "Privacy_Accessibility"
        }
    }

    private func request() {
        switch self {
        case .screenCapture: _ = CGRequestScreenCaptureAccess()
        case .accessibility: _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        }
    }
}
