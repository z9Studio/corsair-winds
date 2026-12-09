import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct CorsairWindsAppMain: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var controller = GameController()

    var body: some Scene {
        WindowGroup("Corsair Winds: Golden Caribbean") {
            RootView(controller: controller)
                .frame(minWidth: 1260, minHeight: 800)
        }
        .defaultSize(width: 1380, height: 860)
    }
}
