# RapidGerman

Native iPhone prototype for iOS 17+. No package dependencies, account, analytics or network client. The starter content includes 50 phrases, six original comprehension questions, one writing prompt and guided speaking practice. It is independent of Goethe-Institut.

## Run

Open RapidGerman.xcodeproj in Xcode 16 or newer. Choose RapidGerman and an iPhone simulator and press Run. For an iPhone, choose your team in Signing & Capabilities and use an available bundle ID. A physical device is recommended for speech.

## GitHub Actions

Push the contents of this directory including .github to the root of your GitHub repository. The iOS workflow is manual only: start it from the Actions tab with **Run workflow**. It runs core tests in a Linux Swift container, then uses a macOS runner to build an unsigned simulator app. Superseded runs on the same branch are canceled. Download and extract the artifact from a successful run. With an iPhone simulator booted, run

    xcrun simctl install booted RapidGerman.app
    xcrun simctl launch booted com.ishan.rapidgerman

The simulator artifact cannot be installed on an iPhone. For local algorithm tests run

    swiftc App/Core.swift Tests/main.swift -o /tmp/rapid-tests && /tmp/rapid-tests

## Offline checks before release

1. Ensure a German voice and on-device German recognition are available on the phone. System assets may require prior installation. Enable airplane mode and disable Wi-Fi.
2. Flip and rate a phrase. Relaunch and verify the card stays scheduled. Review intervals use the SM-2 recurrence with four grades (1, 3, 4, 5). Failed cards return the next day.
3. Search for Bahnhof. Play and repeat the phrase. Wait for the transcript before tapping Finish, which scores the latest partial result. Compare a second attempt with a deliberately different word. Text similarity cannot diagnose phonetic errors.
4. Deny microphone access and verify other sections still work. Test backgrounding during recording. Audio and transcripts are never written to disk by the app. Review data is stored under Application Support with backup exclusion requested. System keyboards and dictation are controlled by iOS.
5. Try all four practice sections. Check feedback and retakes. Writing is self-assessed and unsaved. Verify German playback offline. Unsupported speech recognition must stay disabled without server fallback.

Before distribution verify signing, add release artwork, audit privacy on hardware and expand the practice material.
