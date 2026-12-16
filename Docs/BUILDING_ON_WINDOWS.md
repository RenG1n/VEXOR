# Building from Windows

Xcode and the iOS SDK require macOS. A Windows machine can edit the Swift sources and use GitHub Actions to run the macOS build.

1. Push changes to the `main` branch.
2. Open the repository's **Actions** tab.
3. Select **VEXOR iOS build**.
4. Wait for the workflow to finish.
5. Download the `vexor-ios-simulator-build` artifact from the run.

The current workflow builds for the iOS Simulator without code signing. It is a build-validation artifact, **not an installable IPA**. Installing on a physical iPhone requires a properly signed app and a supported installation method.

For a local macOS build:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project VEXOR.xcodeproj -scheme VEXOR -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```
