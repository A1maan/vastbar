import AppKit
import SwiftUI

#if canImport(VastBarKit)
import VastBarKit
#endif

final class VastBarAppDelegate: NSObject, NSApplicationDelegate {
    var appState: AppState?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        if let appState {
            SettingsWindowController.shared.configure(appState: appState)
        }
    }
}

@main
struct VastBarApp: App {
    @NSApplicationDelegateAdaptor(VastBarAppDelegate.self) private var appDelegate
    @StateObject private var appState = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContentView(appState: appState, onOpenSettings: {
                SettingsWindowController.shared.open()
            })
                .frame(width: 420, height: 580)
                .onAppear {
                    // Give the delegate a reference so it can configure
                    // the SettingsWindowController on first launch.
                    appDelegate.appState = appState
                    SettingsWindowController.shared.configure(appState: appState)
                }
        } label: {
            if let nsImage = NSImage(named: "vastbar_menuicon") {
                Image(nsImage: nsImage)
                    .renderingMode(.original)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .accessibilityLabel("Vast.ai Status")
            } else {
                VastLogoMark()
                    .frame(width: 18, height: 14)
                    .accessibilityLabel("Vast.ai Status")
            }
        }
        .menuBarExtraStyle(.window)
    }
}
