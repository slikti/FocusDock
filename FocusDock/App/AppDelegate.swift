import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    // Dock-less / tray-only behaviour comes from LSUIElement in Info.plist.
    // Do NOT call setActivationPolicy(.accessory) here — it conflicts with the
    // SwiftUI MenuBarExtra and can prevent the menu bar item from registering.

    @MainActor
    func configure(model: FocusModel) {
        // No floating HUD anymore — kept for call-site compatibility.
    }
}
