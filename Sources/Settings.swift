import Foundation
import ServiceManagement

let repositoryURL = URL(string: "https://github.com/super-iiiidol/pretty-dock")!

enum Preferences {
    static let didChange = Notification.Name("PreferencesDidChange")

    static var menuBarIcon: MenuBarIconStyle {
        get {
            let raw = UserDefaults.standard.string(forKey: "menuBarIcon") ?? ""
            return MenuBarIconStyle(rawValue: raw) ?? .original
        }
        set {
            guard newValue != menuBarIcon else { return }
            UserDefaults.standard.set(newValue.rawValue, forKey: "menuBarIcon")
            NotificationCenter.default.post(name: didChange, object: nil)
        }
    }

    /// File logging is opt-in. Diagnostic command-line modes bypass this flag.
    static var loggingEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "loggingEnabled") }
        set {
            guard newValue != loggingEnabled else { return }
            UserDefaults.standard.set(newValue, forKey: "loggingEnabled")
            NotificationCenter.default.post(name: didChange, object: nil)
        }
    }

}

/// Login item through SMAppService.
enum LaunchAtLogin {
    static var isEnabled: Bool { SMAppService.mainApp.status == .enabled }

    static func set(_ enabled: Bool) {
        let service = SMAppService.mainApp
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            log("login item: \(error.localizedDescription)")
        }
        // The user may still have to allow it under Login Items.
        if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        log("login item status: \(service.status.rawValue)")
        NotificationCenter.default.post(name: Preferences.didChange, object: nil)
    }
}
