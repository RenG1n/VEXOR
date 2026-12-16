# Changelog

## Unreleased

- Added a central read-only capability registry.
- Added Darwin OS build-string detection where the system exposes it.
- Added tests for default capability states and validation-state propagation.
- Added a GitHub Actions device build that packages an unsigned IPA alongside
  the iOS Simulator test artifact.
- Clarified the distinction between an unsigned IPA and an installable,
  signed application.

## 0.1.0 — 2026-12-16

- Initial native SwiftUI application shell.
- Added read-only device and OS diagnostics.
- Added explicit unavailable states for jailbreak capabilities.
- Added XcodeGen project definition and macOS GitHub Actions build workflow.
