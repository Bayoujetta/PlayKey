# Contributing to PlayKey

## Report a problem

Search [existing issues](https://github.com/Bayoujetta/PlayKey/issues) first. For a new report, include your PlayKey and macOS versions, Intel or Apple silicon, how you installed PlayKey, and which mode you selected. Describe what was open before pressing Play, what you expected, and what actually happened.

If a browser or another player responds, try again after closing its media tabs. PlayKey only sees the request if macOS launches Music. For Spotify playback, include whether the app was already open and whether it had a playable queue. Remove personal information from screenshots and logs.

## Develop and test

Fork the repository and create a branch from the latest `main`. Follow the [local build instructions](README.md#build-from-source). The debug build uses the same preferences as the installed app. Quit the installed copy before launching a development build.

Run `./script/build_and_run.sh --test` from the project root in a graphical Mac session. The tests use isolated preferences and simulated player actions. They do not require Spotify, a Developer ID certificate, or a paid Apple Developer account.

For changes to player behavior, save Music edits first. In a test session, verify the following where possible.

- With no other player active, select each mode and press Play. Check what opens. In Spotify mode wait for Spotify to finish launching and press Play again.
- Switch modes with both players open. Music and None should request a normal Spotify quit. Restarting PlayKey alone should leave Spotify running.
- Check that hiding and restoring the menu icon preserves the mode. Quit and reopen PlayKey to check the saved selection.
- Use `./script/build_and_run.sh --missing-spotify` to build a separate test app for missing-player behavior. Quit other copies first. There is no need to uninstall Spotify.

## Send a pull request

Keep a change focused. Explain the user-visible behavior, include tests for new routing decisions, and describe which hardware and macOS versions you tested. Include before-and-after screenshots for visual changes. Keep local signing credentials, build products, and unrelated Xcode settings out of the commit. Retain the [MIT notice](LICENSE) and credit to the original noTunes project.
