# PlayKey

PlayKey is a macOS menu bar app for choosing what happens when macOS launches Apple Music. It is based on [noTunes](https://github.com/tombonez/noTunes) by Tom Taylor, released under the [MIT license](LICENSE).

Quit noTunes before opening PlayKey. Click the menu bar icon with either mouse button. A checkmark shows the saved choice.

| Mode | When Music launches |
| --- | --- |
| Music | Let Music open normally. |
| Spotify | Close Music and open Spotify if installed. Playback is up to Spotify. |
| None (default) | Close Music without opening anything else. |

Selecting Spotify or None immediately force-quits Music if open. Starting PlayKey in either mode does the same. Save any Music edits first. Changing modes never opens Spotify.

PlayKey watches launches of Music and legacy iTunes. This includes manual launches and opening audio files. Choose Music first to use it. When macOS sends Play/Pause directly to a running player or browser, PlayKey stays out of the way.

**Hide Icon** keeps the current mode active. Open the running PlayKey app again from Finder to restore the menu. Choose **Quit PlayKey** to stop it. Preferences are separate from noTunes.

## Local development

The command-line build targets macOS 13 or later on the current Mac architecture. It uses Swift, AppKit, iconutil and codesign. Release signing requires the configured Developer ID Application identity and access to Apple's timestamp service.

- `./script/build_and_run.sh --test` runs isolated mode and menu checks in a graphical login session.
- `./script/build_and_run.sh --build` creates and verifies `build/PlayKey.app` without launching it.
- `./script/build_and_run.sh --verify` builds, launches and checks the process. The Codex Run action builds and launches.
- `./script/build_and_run.sh --missing-spotify` creates a separately identified, ad hoc signed test app with an invalid Spotify identifier. Run it alone in Spotify mode.

The Xcode project uses local signing for Debug and Developer ID for Release. The menu is created in Swift. The upstream XIB is retained for reference and excluded from resources.
