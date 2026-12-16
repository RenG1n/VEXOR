# Changelog

## Unreleased

- Added a privacy-conscious diagnostic report export.
- Added a refresh action to recapture device metadata and rerun checks.
- Added report and pending-validation state tests.
- Updated capability presentation so pending validation is informational,
  rather than being presented as a failed check.

## 0.3.0-dev — 2026-12-16

- Added a privacy-conscious diagnostic report export.
- Added refreshable device diagnostics.
- Expanded unit test coverage for diagnostic report content and privacy.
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
