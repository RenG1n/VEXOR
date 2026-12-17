# Changelog

## 1.5.0-dev — 2026-12-17

- Added a six-point per-lead review checklist for exact target, reproducibility, independent review, recovery, platform mitigations, and provenance/license.
- Added persistent checklist progress to local research records with backward-compatible decoding for existing records and backups.
- Added review checklist controls and progress indicators to research lead details and list rows.
- Added checklist updates to the local audit history.
- Preserved checklist progress when editing a research lead.
- Added tests proving checklist persistence, legacy defaults, immutable toggling, and that completion never changes the unverified state.
- Updated app version to 1.5.0 (build 15).

## 1.4.0-dev — 2026-12-17

- Added a shared exact-target assessment service for physical-device, hardware, iOS-version, and runtime OS-build checks.
- Added an explicit target-profile diagnostic item to the Home and Diagnostics screens.
- Reused the same assessment in the Research Roadmap to prevent status drift between screens.
- Changed the roadmap's default exploit provider to the evidence-based provider used by diagnostics.
- Added tests for simulator rejection, hardware/version mismatch, missing or whitespace-only OS build, and diagnostic target status.
- Updated app version to 1.4.0 (build 14).


## 1.3.0-dev — 2026-12-17

- Added a versioned, machine-readable JSON diagnostic report (schema version 1).
- Included exact target metadata, optional OS build, execution environment, and stable diagnostic states.
- Added explicit read-only limitations and privacy declarations to the JSON payload.
- Built the JSON payload from an allowlist, excluding device name, serial number, and UDID.
- Added XCTest coverage for schema fields, missing OS-build metadata, and privacy boundaries.
- Added a native JSON file export action on the Home screen.
- Updated the iPhone14,7 research assessment with the Terminus announcement and the A14+ SPTM-bypass gap.\n- Updated app version to 1.3.0 (build 13).


## 1.2.0-dev — 2026-12-17

- Added a local integrity audit for duplicate IDs, incomplete target metadata, invalid HTTPS sources, empty categories, and repeated exact targets.
- Added a live integrity summary to the Evidence screen.
- Added unit tests for clean records, duplicate identifiers, invalid sources, and duplicate targets.
- Kept the audit read-only; it does not modify records or verify exploit claims.
- Updated app version to 1.2.0 (build 12).


## 1.1.0-dev — 2026-12-17

- Added a persistent local audit history for create, edit, delete, and backup import events.
- Limited history storage to the latest 200 events.
- Added damaged-library detection and a visible recovery warning.
- Preserved undecodable stored bytes and blocked edits/deletions until a valid backup is imported.
- Added tests for history persistence and corrupted-data protection.
- Updated app version to 1.1.0 (build 11).


## 1.0.0-dev — 2026-12-17

- Added editing for saved research leads with prefilled fields and validation.
- Preserved record UUID and creation timestamp while refreshing the update timestamp.
- Added persistence and invalid-source tests for editing.
- Kept edited entries unverified and isolated from compatibility decisions.
- Updated app version to 1.0.0 (build 10).


## 0.9.0-dev — 2026-12-17

- Added text search across target metadata, notes, and source URLs.
- Added category filtering and visible filtered/total record counts.
- Kept search and filtering presentation-only; they do not affect validation or compatibility.
- Updated app version to 0.9.0 (build 9).

## 0.8.0-dev — 2026-12-17

- Added research categories and detailed evidence-record sheets.
- Added added/updated timestamps while preserving compatibility with existing local records.
- Added a legacy-record decoding test for records without category metadata.
- Added file-size preflight checks before reading imported backup files.
- Kept all user-entered records unverified and isolated from exploit compatibility.
- Updated app version to 0.8.0 (build 8).

## 0.7.0-dev — 2026-12-17

- Added versioned JSON export and import for the local evidence library.
- Added schema-version, file-size, entry-count, and HTTPS-source validation.
- Merged imported records by UUID without overwriting existing entries.
- Added duplicate-ID handling and backup round-trip/safety tests.
- Kept imported records unverified and separate from the production compatibility catalogue.
- Updated app version to 0.7.0 (build 7).

## 0.6.0-dev — 2026-12-17

- Added a local research-lead library with persistent storage.
- Added exact hardware, iOS version, OS build, HTTPS source, and optional notes fields.
- Added basic HTTPS URL validation and candidate deletion.
- Kept saved research leads separate from the production compatibility evidence catalogue.
- Added a dedicated Evidence tab and updated app version to 0.6.0 (build 6).

## 0.5.0-dev — 2026-12-17

- Added an exact-build compatibility assessment service.
- Added strict matching for hardware identifier, iOS version, and Darwin OS build.
- Added explicit handling for missing build metadata and mismatched builds.
- Required independent validation before matching evidence can report available.
- Kept the production evidence catalogue empty until reviewed evidence exists.
- Added unit tests for exact match, hardware mismatch, OS-build mismatch, and validation gates.
- Updated the default diagnostics provider and app version to 0.5.0 (build 5).

## 0.4.0-dev — 2026-12-17

- Added refreshable device diagnostics with a last-checked timestamp.
- Added a refresh action and loading state to the diagnostics screen.
- Made CI fail when no iPhone Simulator runtime is available for XCTest execution.
- Updated project version to 0.4.0 (build 4).

## 0.3.0

- Added central capability reporting and diagnostic export.
- Added a research roadmap and exact-target research documentation.

## 0.2.0

- Added the native SwiftUI application shell and device identification.

## 0.1.0

- Initial repository structure and CI workflow.
