# PlayKey

<img src="PlayKey/Assets.xcassets/AppIcon.appiconset/AppIcon-128.png" width="88" align="right" alt="PlayKey">

Choose what happens when you press Play on a Mac with nothing playing. Click the menu bar icon to select **Music**, **Spotify**, or **None**. PlayKey remembers your choice across restarts.

Requires macOS 13 or later. Spotify mode uses the Spotify desktop app.

## Before you open PlayKey

**Save any edits in Apple Music first.** The default mode is None. It force-quits Music when PlayKey starts. Quit noTunes and disable its login item before running PlayKey. Running both can prevent Music mode from working.

## Choose a mode

| Mode | When you select it | When macOS tries to open Music |
| --- | --- | --- |
| Music | Ask Spotify to quit. | Let Music open. |
| Spotify | Close Music. | Close Music and bring Spotify forward. If Spotify is missing, nothing opens. |
| None | Close Music and ask Spotify to quit. | Close Music without opening a player. |

Selecting a mode never opens a player. Selecting None again closes both players again. PlayKey only asks Spotify to quit on an explicit menu selection. You can still open Spotify manually in any mode.

PlayKey observes launches of Apple Music and legacy iTunes. This includes opening Music yourself or double-clicking a song. Choose Music first if you want to use it. When a browser tab or another player already has the media keys, macOS may send Play directly to it.

## Using Spotify

Press Play once, wait for Spotify to open, then press Play again to resume a playable queue. If macOS tries to launch Music a second time, PlayKey asks the Spotify instance it opened to play. Manually opening Music again can also trigger playback.

The first playback request may prompt you to allow PlayKey to control Spotify. You can review this under **System Settings → Privacy & Security → Automation**. PlayKey uses a monochrome icon derived locally from the installed Spotify app, with a play circle as a fallback.

## Install and manage

[Download PlayKey 1.0.0](https://github.com/Bayoujetta/PlayKey/releases/download/v1.0.0/PlayKey-1.0.0.zip) for Apple silicon and Intel Macs. Unzip the archive and move PlayKey.app to Applications. The [release](https://github.com/Bayoujetta/PlayKey/releases/tag/v1.0.0) includes a SHA-256 checksum. The app is signed with Developer ID and notarized by Apple.

### Homebrew

For a fresh install from [our Homebrew tap](https://github.com/Bayoujetta/homebrew-tap), run the following commands. Skip the trust command if your Homebrew version predates it.

```sh
brew tap bayoujetta/tap
brew trust --cask bayoujetta/tap/playkey
brew install --cask bayoujetta/tap/playkey
```

Use one installation method at a time. For a Homebrew installation, update with `brew upgrade --cask bayoujetta/tap/playkey` or remove with `brew uninstall --cask bayoujetta/tap/playkey`.

### Login and menu bar

- For automatic startup, add PlayKey under **System Settings → General → Login Items**.
- **Hide Icon** keeps the current mode active. Open PlayKey again from Finder to restore the icon.
- To uninstall a manual copy, quit PlayKey, remove it from Login Items, and move PlayKey.app to the Trash. You can then reopen noTunes if desired.

## Build from source

From the repository root on a Mac with Xcode installed, run the following commands to test and build a locally signed app. The tests require a graphical login session.

```sh
./script/build_and_run.sh --test
xcodebuild -scheme PlayKey -configuration Debug -derivedDataPath build/Local \
  CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build
open build/Local/Build/Products/Debug/PlayKey.app
```

The maintainer's release build uses Developer ID signing and the Apple Events entitlement. The menu is implemented in Swift. The original XIB is excluded from the build.

## Credits

Based on [noTunes](https://github.com/tombonez/noTunes) by Tom Taylor. PlayKey retains the original [MIT license](LICENSE) and copyright notice. This independent project is unaffiliated with Apple or Spotify.
