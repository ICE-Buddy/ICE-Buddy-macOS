//
//  AppDelegate.swift
//  Train Buddy
//
//  Created by Frederik Riedel on 16.11.21.
//

import Cocoa
import LaunchAtLogin
import ServiceManagement

private protocol LegacyLoginItemStatus {
    static var isEnabled: Bool { get }
}

private enum LegacyLoginItem: LegacyLoginItemStatus {
    // Reading the deprecated API is necessary only to preserve pre-macOS 13 registrations.
    @available(*, deprecated)
    static var isEnabled: Bool {
        guard let bundleIdentifier = Bundle.main.bundleIdentifier,
              let jobs = SMCopyAllJobDictionaries(kSMDomainUserLaunchd)?.takeRetainedValue()
                as? [[String: Any]] else { return false }
        let identifier = "\(bundleIdentifier)-LaunchAtLoginHelper"
        return jobs.first { $0["Label"] as? String == identifier }?["OnDemand"] as? Bool ?? false
    }
}

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    


    func applicationDidFinishLaunching(_ aNotification: Notification) {
        migrateLaunchAtLogin()
        MenuBarController.shared.refreshMenuBarItems()
    }

    private func migrateLaunchAtLogin() {
        if #available(macOS 13, *), (LegacyLoginItem.self as LegacyLoginItemStatus.Type).isEnabled {
            // Keep the existing helper until the main app can actually launch at login.
            // The package's migration otherwise removes it even if registration fails.
            let service = SMAppService.mainApp
            do {
                if service.status != .enabled && service.status != .requiresApproval {
                    try service.register()
                }
            } catch {
                NSLog("Could not migrate launch at login: %@", error.localizedDescription)
                return
            }

            guard service.status == .enabled else { return }
        }

        LaunchAtLogin.migrateIfNeeded()
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }


    
}

