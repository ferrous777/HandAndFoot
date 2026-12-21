# Hand & Foot Score Tracker

An iPad app for keeping score in Hand & Foot card games.

## Features

- Scores for up to 4 players, round by round
- Customizable scoring rules
- Canasta and going-out bonuses
- A leaderboard
- Light and dark mode

## Building

Open `Hand and Foot/Hand and Foot.xcodeproj` in Xcode 26 or later and run the `Hand and Foot` scheme. The app supports iOS 17.6 and later, is written in Swift 6, and has no package dependencies.

```sh
cd "Hand and Foot"
xcodebuild -project "Hand and Foot.xcodeproj" -scheme "Hand and Foot" \
  -destination 'platform=iOS Simulator,name=iPad (A16)' test
```

GitHub Actions runs the same build and tests on every push (`.github/workflows/ci.yml`).

## Repository layout

| Path | Contents |
| --- | --- |
| `Hand and Foot/` | The Xcode project, app source and unit tests |
| `docs/` | The support and privacy pages, published with GitHub Pages at [ferrous777.github.io/HandAndFoot](https://ferrous777.github.io/HandAndFoot/) ([support](https://ferrous777.github.io/HandAndFoot/support.html), [privacy](https://ferrous777.github.io/HandAndFoot/privacy.html)). See [GITHUB_PAGES_SETUP.md](GITHUB_PAGES_SETUP.md). |
| `Hand and Foot/Hand and Foot/PrivacyInfo.xcprivacy` | The App Store privacy manifest: no tracking, no data collected, `UserDefaults` for the app's own settings (reason CA92.1). It agrees with `docs/privacy.md`. |
| `fastlane/` | App Store metadata and lanes for uploading it. See [FASTLANE_SETUP.md](FASTLANE_SETUP.md). |
| `release/` | Release notes: the App Store metadata draft and TestFlight checklists |

## License

Copyright © 2024 Zachary Heusinkveld. All rights reserved.
