# PlayKey

PlayKey is a macOS menu bar app for choosing what happens when macOS launches Apple Music. It is based on [noTunes](https://github.com/tombonez/noTunes) by Tom Taylor, released under the [MIT license](LICENSE).

Quit noTunes before opening PlayKey. Click the menu bar icon with either mouse button. A checkmark shows the saved choice.

| Mode | When selected in the menu | When Music launches |
| --- | --- | --- |
| Music | Ask Spotify to quit. | Let Music open normally. |
| Spotify | Close Music. | Close Music and bring Spotify forward if installed. A second Play request starts playback. |
| None (default) | Close Music and ask Spotify to quit. | Close Music without opening anything else. |

Spotify mode uses a monochrome logo derived from the installed Spotify icon. It adapts to the menu bar background and falls back to a play circle if the logo is unavailable. Wait for Spotify to finish opening before pressing Play again. If macOS sends the second press to Music, PlayKey sends a Play command to the Spotify instance it opened. Allow PlayKey to control Spotify when prompted. You can change this in System Settings → Privacy & Security → Automation. Spotify needs a playable queue. Once Spotify owns the media keys, it handles pause and resume directly.

Because PlayKey observes Music launches, manually opening Music again in this mode can also start Spotify playback.

Selecting Spotify or None immediately force-quits Music if open. Starting PlayKey in either mode does the same. Save any Music edits first. Changing modes never opens either player.

PlayKey only asks Spotify to quit when you explicitly select Music or None. It never forces Spotify to quit. You can open Spotify manually in any mode. Restarting PlayKey or logging in leaves Spotify alone. Wait for Spotify to quit before pressing Play. A browser or another active player may still receive the key.

PlayKey watches launches of Music and legacy iTunes. This includes manual launches and opening audio files. Choose Music first to use it. When macOS sends Play/Pause directly to a running player or browser, PlayKey stays out of the way.

**Hide Icon** keeps the current mode active. Open the running PlayKey app again from Finder to restore the menu. Choose **Quit PlayKey** to stop it. Preferences are separate from noTunes.

## Local development

The command-line build targets macOS 13 or later on the current Mac architecture. It uses Swift, AppKit, iconutil and codesign. Release signing requires the configured Developer ID Application identity and access to Apple's timestamp service.

- `./script/build_and_run.sh --test` runs isolated mode and menu checks in a graphical login session.
- `./script/build_and_run.sh --build` creates and verifies `build/PlayKey.app` without launching it.
- `./script/build_and_run.sh --verify` builds, launches and checks the process. The Codex Run action builds and launches.
- `./script/build_and_run.sh --missing-spotify` creates a separately identified, ad hoc signed test app with an invalid Spotify identifier. Run it alone in Spotify mode.

The Xcode project uses local signing for Debug and Developer ID for Release. The menu is created in Swift. The upstream XIB is retained for reference and excluded from resources.
