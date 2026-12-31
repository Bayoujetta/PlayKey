//
//  AppDelegate.swift
//  noTunes
//
//  Created by Tom Taylor on 04/01/2017.
//  Copyright © 2017 Twisted Digital Ltd. All rights reserved.
//

import Cocoa

enum Mode: String, CaseIterable {
    case music, spotify, none

    init(defaults: UserDefaults) {
        self = Mode(rawValue: defaults.string(forKey: "mode") ?? "") ?? .none
    }

    func handle(_ id: String?, launching: Bool, close: () -> Void, openSpotify: () -> Void) {
        guard self != .music, id == "com.apple.Music" || id == "com.apple.iTunes" else { return }
        close()
        if launching && self == .spotify { openSpotify() }
    }
}

#if !TESTING
@main
#endif
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let defaults: UserDefaults
    private(set) var mode: Mode
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        mode = Mode(defaults: defaults)
        super.init()
    }

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureMenu()
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(willLaunch(_:)),
            name: NSWorkspace.willLaunchApplicationNotification, object: nil)
        applyToRunningApps()
    }

    func configureMenu() {
        for choice in Mode.allCases {
            let item = menu.addItem(withTitle: choice.rawValue.capitalized,
                                    action: #selector(selectMode(_:)), keyEquivalent: "")
            item.representedObject = choice.rawValue
            item.target = self
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "Hide Icon", action: #selector(hideIcon), keyEquivalent: "").target = self
        menu.addItem(.separator())
        let name = ProcessInfo.processInfo.processName
        menu.addItem(withTitle: "Quit " + name, action: #selector(NSApplication.terminate(_:)),
                     keyEquivalent: "q").target = NSApp
        statusItem.menu = menu
        statusItem.isVisible = !defaults.bool(forKey: "hideIcon")
        refreshMenu()
    }

    private func refreshMenu() {
        for item in menu.items {
            item.state = (item.representedObject as? String) == mode.rawValue ? .on : .off
        }
        let image = NSImage(named: mode == .music ? "StatusBarButtonImage" : "StatusBarButtonImageActive")
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.title = image == nil ? "♫" : ""
        statusItem.button?.toolTip = "Play key: " + mode.rawValue.capitalized
    }

    @objc func selectMode(_ item: NSMenuItem) {
        guard let raw = item.representedObject as? String, let choice = Mode(rawValue: raw) else { return }
        mode = choice
        defaults.set(raw, forKey: "mode")
        refreshMenu()
        applyToRunningApps()
    }

    @objc func hideIcon() {
        defaults.set(true, forKey: "hideIcon")
        statusItem.isVisible = false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        defaults.set(false, forKey: "hideIcon")
        statusItem.isVisible = true
        refreshMenu()
        return true
    }

    private func applyToRunningApps() {
        for app in NSWorkspace.shared.runningApplications {
            handle(app, launching: false)
        }
    }

    @objc private func willLaunch(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
        handle(app, launching: true)
    }

    private func handle(_ app: NSRunningApplication, launching: Bool) {
        mode.handle(app.bundleIdentifier, launching: launching, close: {
            app.forceTerminate()
        }, openSpotify: {
            let workspace = NSWorkspace.shared
            #if MISSING_SPOTIFY
            let id = "invalid.test.missing-spotify"
            #else
            let id = "com.spotify.client"
            #endif
            guard let url = workspace.urlForApplication(withBundleIdentifier: id) else { return }
            workspace.openApplication(at: url, configuration: .init(), completionHandler: nil)
        })
    }
}
