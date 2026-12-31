//
//  AppDelegate.swift
//  PlayKey
//
//  Created by Tom Taylor on 04/01/2017.
//  Copyright © 2017 Twisted Digital Ltd. All rights reserved.
//

import Cocoa

enum PlayerEvent: CaseIterable {
    case startup, menuSelection, willLaunch
}

enum Mode: String, CaseIterable {
    case music, spotify, none

    init(defaults: UserDefaults) {
        self = Mode(rawValue: defaults.string(forKey: "mode") ?? "") ?? .none
    }

    func handle(_ id: String?, event: PlayerEvent, closeMusic: () -> Void,
                quitSpotify: () -> Void, openSpotify: () -> Void) {
        if id == "com.spotify.client" {
            if event == .menuSelection && self != .spotify { quitSpotify() }
            return
        }
        guard self != .music, id == "com.apple.Music" || id == "com.apple.iTunes" else { return }
        closeMusic()
        if event == .willLaunch && self == .spotify { openSpotify() }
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
        applyToRunningApps(on: .startup)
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
        case .music: image = Self.musicNoteIcon
        case .none: image = Self.blockedNoteIcon
        case .spotify:
            image = Self.spotifyIcon
        }
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.title = image == nil ? "♫" : ""
        statusItem.button?.toolTip = "Play key: " + mode.rawValue.capitalized
    }

    static let musicNoteIcon = noteIcon(blocked: false)
    static let blockedNoteIcon = noteIcon(blocked: true)

    private static func noteIcon(blocked: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 20, height: 20), flipped: true) { _ in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            ctx.setFillColor(NSColor.black.cgColor)
            ctx.setStrokeColor(NSColor.black.cgColor)
            ctx.saveGState()
            ctx.translateBy(x: 7.8, y: 13.5)
            ctx.rotate(by: -0.35)
            let w: CGFloat = 5.4
            ctx.fillEllipse(in: CGRect(x: -w/2, y: -w*0.37, width: w, height: w*0.74))
            ctx.restoreGState()

            ctx.move(to: CGPoint(x: 8.7, y: 13.1))
            ctx.addLine(to: CGPoint(x: 8.7, y: 4.0))
            ctx.addLine(to: CGPoint(x: 10.4, y: 4.0))
            ctx.addCurve(to: CGPoint(x: 14.1, y: 10.8), control1: CGPoint(x: 10.8, y: 6.5), control2: CGPoint(x: 16, y: 6.5))
            ctx.addQuadCurve(to: CGPoint(x: 10.4, y: 7.5), control: CGPoint(x: 13.1, y: 8.6))
            ctx.addLine(to: CGPoint(x: 10.4, y: 13.1))
            ctx.fillPath()

            if blocked {
                // Clear a narrow gap so the slash stays distinct from the note.
                func slash(_ width: CGFloat) {
                    ctx.setLineWidth(width)
                    ctx.move(to: CGPoint(x: 3.8, y: 3.8))
                    ctx.addLine(to: CGPoint(x: 16.2, y: 16.2))
                    ctx.strokePath()
                }
                ctx.setBlendMode(.clear)
                slash(3.35)
                ctx.setBlendMode(.normal)
                slash(1.65)
            }
            ctx.setLineWidth(1.55)
            ctx.strokeEllipse(in: CGRect(x: 1.1, y: 1.1, width: 17.8, height: 17.8))
            return true
        }
        image.isTemplate = true
        return image
    }

    static let spotifyIcon: NSImage? = {
        #if !MISSING_SPOTIFY
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.spotify.client"),
           let resource = Bundle(url: url)?.url(forResource: "AppIcon", withExtension: "icns"),
           let icon = NSImage(contentsOf: resource), let logo = spotifyTemplate(from: icon) {
            return logo
        }
        #endif
        return NSImage(systemSymbolName: "play.circle.fill", accessibilityDescription: "Spotify")?
                .withSymbolConfiguration(.init(pointSize: 16, weight: .medium))
    }()

    // Isolate the green disc from the installed artwork. The black waves become
    // transparent so AppKit can tint the logo for the current menu bar.
    static func spotifyTemplate(from icon: NSImage) -> NSImage? {
        let n = 256
        guard let data = icon.tiffRepresentation, let source = NSBitmapImageRep(data: data),
              let mask = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: n, pixelsHigh: n,
                  bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                  colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let bytes = mask.bitmapData else { return nil }

        var bounds = CGRect.null
        var count = 0
        for y in 0..<n {
            for x in 0..<n {
                guard let color = source.colorAt(x: x * source.pixelsWide / n,
                                                  y: y * source.pixelsHigh / n)?.usingColorSpace(.sRGB)
                    else { return nil }
                let alpha = min(1, max(0, (color.greenComponent - color.redComponent - 0.06) / 0.66))
                    * color.alphaComponent
                if alpha > 0.5 {
                    bounds = bounds.union(CGRect(x: x, y: y, width: 1, height: 1))
                    count += 1
                }
                let pixel = bytes + y * mask.bytesPerRow + x * 4
                pixel[0] = 0
                pixel[1] = 0
                pixel[2] = 0
                pixel[3] = UInt8((alpha * 255).rounded())
            }
        }
        // Fall back to the play symbol if Spotify changes its artwork.
        guard count > n * n / 10, count < n * n / 2,
              abs(bounds.width - bounds.height) < 10,
              let logo = mask.cgImage?.cropping(to: bounds.insetBy(dx: -1, dy: -1)) else { return nil }
        let image = NSImage(cgImage: logo, size: NSSize(width: 17, height: 17))
        image.isTemplate = true
        return image
    }

    @objc func selectMode(_ item: NSMenuItem) {
        guard let raw = item.representedObject as? String, let choice = Mode(rawValue: raw) else { return }
        if choice != .spotify { openedPlayer = nil }
        mode = choice
        defaults.set(raw, forKey: "mode")
        refreshMenu()
        applyToRunningApps(on: .menuSelection)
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

    private func applyToRunningApps(on event: PlayerEvent) {
        for app in NSWorkspace.shared.runningApplications {
            handle(app, event: event)
        }
    }

    @objc private func willLaunch(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
        handle(app, event: .willLaunch)
    }

    private func handle(_ app: NSRunningApplication, event: PlayerEvent) {
        mode.handle(app.bundleIdentifier, event: event, closeMusic: {
            app.forceTerminate()
        }, quitSpotify: {
            // Let Spotify save its session. Never escalate to a forced quit.
            app.terminate()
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
