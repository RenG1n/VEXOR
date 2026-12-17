# Changelog

## Unreleased

- Updated the iPhone14,7 / iOS 27.2.1 compatibility assessment from the December 16, 2026 public research snapshot.
- Documented the Terminus announcement as an unverified research claim rather than a released jailbreak or a complete exploit chain.

## 0.4.0-dev — 2026-12-17

- Added automatic diagnostics refresh when the app appears.
- Added a refresh action to the Diagnostics tab and a visible last-checked time.
- Added a loading state while diagnostic results are unavailable.
- Updated CI to serialize validation runs and fail if no iPhone Simulator is available for XCTest execution.
- Updated the project version to 0.4.0 (build 4).


- Updated the iPhone14,7 / iOS 27.2.1 compatibility assessment from the
  December 16, 2026 public research snapshot.
- Documented the Terminus announcement as an unverified research claim rather
  than a released jailbreak or a complete exploit chain.

## 0.3.0-dev — 2026-12-16

- Added a research roadmap that distinguishes verified target identification,
  blocked exploit prerequisites, and unimplemented jailbreak components.
- Added tests to ensure the default roadmap never claims jailbreak readiness.
- Added a privacy-conscious diagnostic report export.
- Added refreshable device diagnostics.
- Added report and pending-validation state tests.
- Updated the project version to 0.3.0 (build 3).

## 0.2.0-dev — 2026-12-16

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
