import Foundation

enum SettingsKey {
    static let haptics = "ce.set.haptics"
    static let reduceMotion = "ce.set.reduceMotion"
}

enum AppSettings {
    static var hapticsEnabled: Bool {
        UserDefaults.standard.object(forKey: SettingsKey.haptics) as? Bool ?? true
    }

    static var reduceMotion: Bool {
        UserDefaults.standard.bool(forKey: SettingsKey.reduceMotion)
    }
}
