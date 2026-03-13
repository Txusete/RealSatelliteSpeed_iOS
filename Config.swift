//
//  Config.swift
//  Real Satellite Speed
//
//  Created by Txus C on 1/3/16.
//  Copyright © 2016 Nena Wapi Corp. All rights reserved.
//

import Foundation
import CoreLocation

class Config {

    static let sharedInstance = Config()

    // 3e671ce086f2e40b6c5173a69dad09ab iphone7
    // 94fe6e0a5d7234dbf5ad3e9a756d037a iphone4s
    // d60483e2da5a6dd1e98c1c4125c43fbd ipad2
    // 92a03ffa24df9aab0ea8eb7412692c71 iphone10
    static let GoogleAddsTestDevice = [
        "d60483e2da5a6dd1e98c1c4125c43fbd",
        "94fe6e0a5d7234dbf5ad3e9a756d037a",
        "92a03ffa24df9aab0ea8eb7412692c71",
        "77ee07e9cbcd0381d0dc8b37e71f4a35"
    ]

    private enum Keys {
        static let unitSelected = "unitSelected"
        static let alarmSet     = "alarmSet"
        static let alarmSpeed   = "alarmSpeed"
    }

    /// The application is running in demo Mode?
    var demoMode = true

    /// Unit selected on the segmented control: 0 = km/h, 1 = miles/h, 2 = m/s
    var unitSelected: Int {
        get { UserDefaults.standard.integer(forKey: Keys.unitSelected) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.unitSelected) }
    }

    var alarmSet: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.alarmSet) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.alarmSet) }
    }

    var alarmSpeed: String {
        get { UserDefaults.standard.string(forKey: Keys.alarmSpeed) ?? "100" }
        set { UserDefaults.standard.set(newValue, forKey: Keys.alarmSpeed) }
    }

    var currentLocation: CLLocation?

    private init() {
        // Migrate old Config.txt if it still exists
        migrateFromLegacyFileIfNeeded()
    }

    /// Saves the current config (no-op — UserDefaults writes synchronously through property setters)
    func saveConfig() {
        // UserDefaults is persisted automatically via property setters.
        // Explicit synchronize is not needed on modern iOS, but kept for safety.
        UserDefaults.standard.synchronize()
    }

    // MARK: - Legacy migration

    private func migrateFromLegacyFileIfNeeded() {
        let configFile = ADTools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("Config.txt")
        guard FileManager.default.fileExists(atPath: configFile.path) else { return }

        do {
            let content = try String(contentsOfFile: configFile.path, encoding: .utf8)
            for item in content.components(separatedBy: "\n") {
                guard item.contains("=") else { continue }
                let parts = item.components(separatedBy: "=")
                let key   = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
                let value = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
                switch key {
                case "Unit Selected": unitSelected = Int(value) ?? 0
                case "Alarm Set":     alarmSet     = NSString(string: value).boolValue
                case "Alarm Speed":   alarmSpeed   = value
                default: break
                }
            }
            // Remove legacy file after migration
            try FileManager.default.removeItem(at: configFile)
        } catch {
            print("Legacy Config migration error: \(error.localizedDescription)")
        }
    }
}
