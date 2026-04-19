import AppKit
import SwiftUI

#if canImport(VastBarKit)
import VastBarKit
#endif

/// Owns the Settings window for the lifetime of the app.
/// Calling `open()` shows and focuses it; the window persists
/// between opens so the user's in-progress edits aren't lost.
final class SettingsWindowController: NSWindowController {

    static let shared = SettingsWindowController()

    private init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 400),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "VastBar Settings"
        window.center()
        window.isReleasedWhenClosed = false   // keep it alive between opens
        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    /// Call this with the shared AppState before first use.
    func configure(appState: AppState) {
        guard let window else { return }
        let view = SettingsView(appState: appState)
            .frame(minWidth: 460, idealWidth: 500, minHeight: 320)
            .padding(20)
        window.contentView = NSHostingView(rootView: view)
        window.setContentSize(window.contentView!.fittingSize)
    }

    func open() {
        NSApp.activate(ignoringOtherApps: true)
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
    }
}
