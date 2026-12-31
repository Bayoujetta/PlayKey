import Cocoa

@main
struct ModeTests {
    @MainActor static func main() {
        _ = NSApplication.shared
        let key = "test." + UUID().uuidString
        let defaults = UserDefaults(suiteName: key)!
        defer { defaults.removePersistentDomain(forName: key) }
        precondition(Mode(defaults: defaults) == .none)
        defaults.set("invalid", forKey: "mode")
        precondition(Mode(defaults: defaults) == .none)
        for mode in Mode.allCases {
            defaults.set(mode.rawValue, forKey: "mode")
            let app = AppDelegate(defaults: defaults)
            app.configureMenu()
            precondition(app.menu.items.filter { $0.state == .on }.map(\.title) == [mode.rawValue.capitalized])
            app.hideIcon()
            precondition(defaults.bool(forKey: "hideIcon") && app.mode == mode)
            _ = app.applicationShouldHandleReopen(NSApp, hasVisibleWindows: false)
            precondition(!defaults.bool(forKey: "hideIcon") && app.mode == mode)
            for id in ["com.apple.Music", "com.apple.iTunes", "com.spotify.client", "other"] {
                for event in PlayerEvent.allCases {
                    var events: [String] = []
                    mode.handle(id, event: event, closeMusic: { events.append("close") },
                                quitSpotify: { events.append("quitSpotify") },
                                openSpotify: { events.append("open") })
                    var expected: [String] = []
                    if id.hasPrefix("com.apple.") && mode != .music {
                        expected = mode == .spotify && event == .willLaunch ? ["close", "open"] : ["close"]
                    }
                    if id == "com.spotify.client" && event == .menuSelection && [.music, .none].contains(mode) {
                        expected = ["quitSpotify"]
                    }
                    precondition(events == expected, "\(mode) \(event) \(id) returned \(events)")
                }
            }
        }
        print("PASS: fallback, restored modes, checkmarks, hide/reopen, 36 startup, menu and launch cases")
    }
}
