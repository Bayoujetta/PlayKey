//
//  AppDelegate.swift
//  PlayKey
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
    private var openedPlayer: NSRunningApplication?
    private var openingPlayer = false
    private var sendingPlay = false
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
        let image: NSImage?
        switch mode {
        case .music: image = NSImage(named: "StatusBarButtonImage")
        case .none: image = NSImage(named: "StatusBarButtonImageActive")
        case .spotify:
            image = NSImage(systemSymbolName: "play.circle.fill", accessibilityDescription: "Spotify")?
                .withSymbolConfiguration(.init(pointSize: 16, weight: .medium))
        }
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.title = image == nil ? "♫" : ""
        statusItem.button?.toolTip = "Play key: " + mode.rawValue.capitalized
    }

    @objc func selectMode(_ item: NSMenuItem) {
        guard let raw = item.representedObject as? String, let choice = Mode(rawValue: raw) else { return }
        if choice != .spotify { openedPlayer = nil }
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
            guard !openingPlayer, !sendingPlay else { return }
            if let player = openedPlayer, !player.isTerminated, player.bundleIdentifier == id {
                startPlayback(pid: player.processIdentifier)
                return
            }
            guard let url = workspace.urlForApplication(withBundleIdentifier: id) else { return }
            openingPlayer = true
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            workspace.openApplication(at: url, configuration: configuration) { [weak self] player, _ in
                DispatchQueue.main.async {
                    self?.openingPlayer = false
                    guard self?.mode == .spotify, let player, !player.isTerminated else { return }
                    self?.openedPlayer = player
                    player.activate(options: [.activateAllWindows])
                }
            }
        })
    }

    private func startPlayback(pid: pid_t) {
        sendingPlay = true
        // Spotify's scripting dictionary defines spfy/Play as resume, never toggle.
        DispatchQueue.global(qos: .userInitiated).async {
            let event = NSAppleEventDescriptor(eventClass: 0x73706679, eventID: 0x506C6179,
                targetDescriptor: NSAppleEventDescriptor(processIdentifier: pid),
                returnID: AEReturnID(kAutoGenerateReturnID), transactionID: AETransactionID(kAnyTransactionID))
            do {
                let reply = try event.sendEvent(options: [.waitForReply, .canInteract], timeout: 30)
                let status = reply.paramDescriptor(forKeyword: keyErrorNumber)?.int32Value ?? 0
                DispatchQueue.main.async { self.finishPlaybackRequest(status) }
            } catch {
                let status = Int32((error as NSError).code)
                DispatchQueue.main.async { self.finishPlaybackRequest(status) }
            }
        }
    }

    private func finishPlaybackRequest(_ status: Int32) {
        sendingPlay = false
        guard status != 0, mode == .spotify else { return }
        let alert = NSAlert()
        alert.messageText = "Spotify couldn’t start playback"
        alert.informativeText = status == -1743
            ? "Allow PlayKey to control Spotify in System Settings → Privacy & Security → Automation."
            : "Choose a track in Spotify and try again. Spotify returned error \(status)."
        alert.runModal()
    }
}
