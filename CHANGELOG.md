# PlayKey changelog

## [Unreleased](https://github.com/Bayoujetta/PlayKey/compare/v1.0.0...main)

- Added a [website](https://bayoujetta.github.io/PlayKey/) with interactive menu previews, installation help, and answers to common questions.
- Added screenshots, contribution instructions, and Homebrew installation steps to the project documentation.

## [1.0.0](https://github.com/Bayoujetta/PlayKey/releases/tag/v1.0.0) · 2026-12-31

First public release for macOS 13 and later, signed with Developer ID and notarized by Apple. The universal app runs on Apple silicon and Intel.

- Choose Music, Spotify, or None from either mouse button. The menu checkmark and icon show your selection.
- Press Play to open Spotify, then press again after it loads to start playback. Spotify control may require Automation permission.
- Select Music to ask Spotify to quit. Select None to close both apps. PlayKey force-quits Apple Music in Spotify and None modes, including when Music is opened manually.
- Keep the selected mode across restarts. Hide the menu bar icon and reopen PlayKey to restore it.
- If Spotify is missing, Spotify mode closes Music without opening a replacement.

Based on [noTunes](https://github.com/tombonez/noTunes) by Tom Taylor.
