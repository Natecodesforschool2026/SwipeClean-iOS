# SwipeClean iOS

A SwiftUI prototype for an iPhone app-cleanup review experience.

## Current prototype

- Dark interface designed for iPhone.
- Swipe left to mark a suggestion for review.
- Swipe right to keep a suggestion.
- Buttons as accessible alternatives to swiping.
- Undo the most recent decision.
- Summary counts and a restart action.

## Important iOS limitations

This is a UI prototype using example categories, not a real installed-app scanner. Third-party iOS apps cannot freely enumerate every installed app, inspect arbitrary per-app storage usage, or silently uninstall apps. A user must manage app removal through Apple's supported iOS flows.

## Build

1. Open Xcode on a Mac.
2. Create a new iOS App project named SwipeClean, using SwiftUI.
3. Set the deployment target to iOS 18 or later.
4. Replace the generated app entry point and ContentView.swift with the files in the SwipeClean folder.
5. Build and run on an iPhone.

A Mac or compatible cloud build environment is required to compile and sign a native iOS app. This repository does not contain a signed IPA.
