import AppKit
import SwiftUI
import NotchCore

struct SettingsView: View {
    @ObservedObject var state: AppState
    @ObservedObject var media: MediaController
    @ObservedObject var shelf: ShelfController

    var body: some View {
        Form {
            Section("General") {
                Toggle("Open at login", isOn: Binding(get: { state.launchAtLogin },
                                                      set: { state.setLaunchAtLogin($0) }))
                    .accessibilityIdentifier("settings-login")
                if let message = state.launchAtLoginMessage {
                    Text(message).font(.caption).foregroundStyle(.secondary)
                }
                Picker("Open the panel with", selection: $state.settings.openMode) {
                    ForEach(OpenMode.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("settings-open-mode")
                if state.settings.openMode == .hover {
                    HStack {
                        Text("Hover delay")
                        Slider(value: Binding(get: { Double(state.settings.hoverDelayMilliseconds) },
                                              set: { state.settings.hoverDelayMilliseconds = Int($0) }),
                               in: Double(AppSettings.hoverDelayRange.lowerBound)...Double(AppSettings.hoverDelayRange.upperBound),
                               step: 50)
                            .accessibilityIdentifier("settings-hover-delay")
                        Text("\(state.settings.hoverDelayMilliseconds) ms")
                            .monospacedDigit()
                            .frame(width: 56, alignment: .trailing)
                    }
                }
            }

            Section("Stay out of the way") {
                Toggle("Hide in full-screen apps and videos", isOn: $state.settings.hideInFullScreen)
                    .accessibilityIdentifier("settings-hide-fullscreen")
                Picker("Show on", selection: $state.settings.displayMode) {
                    ForEach(DisplayMode.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .accessibilityIdentifier("settings-display-mode")
                Toggle("Show a small pill on displays without a notch", isOn: $state.settings.showOnDisplaysWithoutNotch)
                    .accessibilityIdentifier("settings-non-notch")
            }

            Section("Music") {
                Toggle("Apple Music", isOn: $state.settings.appleMusicEnabled)
                    .accessibilityIdentifier("settings-apple-music")
                Toggle("Spotify", isOn: $state.settings.spotifyEnabled)
                    .accessibilityIdentifier("settings-spotify")
                Text("Lintel asks for permission the first time it controls a player. You can change this in System Settings > Privacy & Security > Automation.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Open Automation settings") { media.openAutomationSettings() }
            }

            Section("Shelf") {
                Stepper("Keep up to \(state.settings.shelfLimit) files",
                        value: $state.settings.shelfLimit, in: AppSettings.shelfLimitRange, step: 5)
                    .accessibilityIdentifier("settings-shelf-limit")
                Button("Clear the shelf") { shelf.clear() }
                    .disabled(shelf.entries.isEmpty)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
    }
}

final class SettingsWindowController: NSWindowController {
    init(state: AppState, media: MediaController, shelf: ShelfController) {
        let host = NSHostingController(rootView: SettingsView(state: state, media: media, shelf: shelf))
        let window = NSWindow(contentViewController: host)
        window.title = "Lintel Settings"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.identifier = NSUserInterfaceItemIdentifier("settings-window")
        window.setAccessibilityIdentifier("settings-window")
        super.init(window: window)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    func present() {
        window?.center()
        NSApp.activate(ignoringOtherApps: true)
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
    }
}
