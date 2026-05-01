# WipeLock App Distribution Design

## Goal

Turn the validated cleaning-mode prototype into **WipeLock**, a polished macOS app that ordinary users can download as a DMG from GitHub. The app should feel native, calm, and premium. It should have a real main window UI rather than living only in the menu bar.

This first public-downloadable version will not require an Apple Developer Program account. It may be unsigned or ad-hoc signed, so users may need to right-click Open or approve it in System Settings. The app and documentation must make that clear.

## Product Shape

WipeLock is a small focused utility:

- Launch app.
- See a refined main window with cleaning-mode preview and status.
- Confirm Accessibility permission is available.
- Click Start Cleaning.
- Screen turns black with a central white progress ring.
- Keyboard is blocked.
- Hold the ring for five seconds to unlock.

The menu bar item stays as a convenience entry, not the primary interface.

## Visual Direction

The app should feel like a premium Apple-adjacent utility:

- Minimal copy.
- Native AppKit controls and window behavior.
- Soft system background colors and thin separators.
- A black preview panel with the white unlock ring as the central visual motif.
- Clear state badges for Accessibility and keyboard lock readiness.
- One strong primary button.
- No busy marketing hero, decorative gradients, or heavy illustration.

The name **WipeLock** should be visible in the main window and app metadata.

## Distribution

The repo should produce:

- `WipeLock.app`
- `WipeLock.dmg`
- Release notes suitable for GitHub Releases
- End-user installation/opening instructions

Because there is no Apple Developer ID yet:

- DMG can be unsigned or ad-hoc signed.
- README and release notes must explain first-open friction.
- Future signed/notarized distribution should remain possible without redesigning the build scripts.

## GitHub Strategy

For ordinary users to download without credentials, the DMG should be hosted in a public GitHub Release or another public download endpoint. Source code may remain private in a separate repository if desired.

Uploading code, creating a repository, or creating a release is a separate action requiring explicit confirmation.

## Implementation Boundaries

Keep the existing cleaning engine:

- `UnlockHoldTracker`
- `KeyboardEventPolicy`
- `KeyboardInterceptor`
- `CleaningModeController`
- `OverlayWindowController`
- `UnlockRingView`

Add or revise UI and packaging:

- Main app window controller
- Native dashboard view
- App identity and bundle metadata
- DMG build script
- Release documentation

## Verification

Automated:

- Core harness passes.
- Swift build passes.
- App bundle script produces `build/WipeLock.app`.
- DMG script produces `build/WipeLock.dmg`.

Manual:

- Opening `WipeLock.app` shows the main window.
- Main window can start cleaning mode.
- Keyboard interception diagnostic count increases after pressing keys in cleaning mode.
- Holding the ring exits cleaning mode.
- Relaunching works.
