//
//  AppDelegate.swift
//  Train Buddy
//
//  Created by Frederik Riedel on 16.11.21.
//

import Cocoa
import Carbon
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
        let showLaunchFeedback = Self.isUserLaunch(NSAppleEventManager.shared().currentAppleEvent)
        migrateLaunchAtLogin()
        MenuBarController.shared.refreshMenuBarItems()
        if showLaunchFeedback {
            MenuBarController.shared.openFromUserRequest()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        MenuBarController.shared.openFromUserRequest()
        return false
    }

    private static func isUserLaunch(_ event: NSAppleEventDescriptor?) -> Bool {
        guard let event = event, event.eventID == kAEOpenApplication else { return false }
        let source = event.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue
        if source == keyAELaunchedAsLogInItem || source == keyAELaunchedAsServiceItem { return false }
        // The pre-macOS 13 login helper launches the main app through NSWorkspace.
        if let senderPID = event.attributeDescriptor(forKeyword: keySenderPIDAttr)?.int32Value,
           let sender = NSRunningApplication(processIdentifier: senderPID),
           sender.bundleIdentifier == Bundle.main.bundleIdentifier.map({ $0 + "-LaunchAtLoginHelper" }) {
            return false
        }
        return true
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

