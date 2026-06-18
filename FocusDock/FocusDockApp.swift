import SwiftUI

@main
struct FocusDockApp: App {
    @StateObject private var model = FocusModel()
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // Primary surface: native menu bar item (tray). No Dock icon.
        MenuBarExtra {
            MenuBarPanelView()
                .environmentObject(model)
        } label: {
            MenuBarLabelView()
                .environmentObject(model)
                .onAppear { appDelegate.configure(model: model) }
        }
        .menuBarExtraStyle(.window)

        // Full control panel, opened on demand from the tray.
        Window("FocusDock", id: "main") {
            MainWindowView()
                .environmentObject(model)
                .frame(minWidth: 900, minHeight: 700)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 980, height: 760)
        .commands {
            CommandGroup(replacing: .appInfo) {}
            CommandMenu("FocusDock") {
                Button("Start Focus") { model.startWork(on: model.plannedOrActiveTasks.first) }
                    .keyboardShortcut("f", modifiers: [.command, .shift])
                Button("Start Rest") { model.startRest() }
                    .keyboardShortcut("r", modifiers: [.command, .shift])
            }
        }
    }
}
