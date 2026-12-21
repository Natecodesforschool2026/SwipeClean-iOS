# SwipeClean

A SwiftUI swipe-style app review prototype with an OLED-black interface and translucent liquid-glass cards.

## What's included

- Swipe left to mark a sample category for review.
- Swipe right to keep it.
- Keep/review counters and undo.
- Dark OLED-inspired background, soft ambient glow, and glass-material surfaces.
- iOS 18+ project configuration generated with XcodeGen.
- GitHub Actions workflow that builds an iOS Simulator app on Apple's macOS runner.

## Build from GitHub (no Mac required)

1. Open the **Actions** tab in this repository.
2. Select **Build SwipeClean**.
3. Tap **Run workflow** and confirm.
4. When the run finishes, open it and download the **SwipeClean-iOS-Simulator** artifact.

The artifact is a simulator build for testing, not an installable iPhone IPA.

## Important iOS limitations

iOS does not let ordinary third-party apps freely list every installed app, read each app's storage use, or uninstall apps on the user's behalf. This prototype uses sample categories and does not scan or delete anything.

## Creating an installable IPA

The workflow currently builds an unsigned Simulator app. Installing on a physical iPhone requires an iPhoneOS device build plus Apple code signing and a provisioning profile for the target device. GitHub Actions can do the build, but it cannot bypass Apple's signing requirements. Do not upload Apple certificates or passwords to this repository.
