import Foundation
import NotchCore

final class AppState: ObservableObject {
    @Published var settings: AppSettings {
        didSet {
            guard settings != oldValue else { return }
            store.save(settings)
            onChange?(settings)
        }
    }
    @Published private(set) var launchAtLogin: Bool
    @Published private(set) var launchAtLoginMessage: String?

    var onChange: ((AppSettings) -> Void)?
    private let store: SettingsStore

    init(store: SettingsStore) {
        self.store = store
        self.settings = store.load()
        self.launchAtLogin = LaunchAtLogin.isEnabled
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            try LaunchAtLogin.set(enabled)
            launchAtLoginMessage = LaunchAtLogin.needsApproval
                ? "Approve Lintel in System Settings > General > Login Items." : nil
        } catch {
            launchAtLoginMessage = "Couldn't change this: \(error.localizedDescription)"
        }
        launchAtLogin = LaunchAtLogin.isEnabled
    }
}
