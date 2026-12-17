# Capability model

VEXOR uses a central, read-only capability registry so the interface cannot
mistake planned components for working jailbreak functionality.

## States

- **Available** — implemented and verified for the exact target.
- **Unavailable** — no implementation is configured or the capability is absent.
- **Requires validation** — evidence exists but has not passed exact-device and exact-build gates.
- **Unsupported** — the provider has explicitly rejected the target.

The default registry reports exploit support, privileged access, bootstrap,
package manager, tweak injection, and persistence as unavailable.

## Device identity

The app records the hardware machine identifier, iOS version, and (when
available) the Darwin OS build string. It does not collect serial numbers,
UDIDs, or the device name in its diagnostic export.

## Diagnostic report

The user can refresh the device snapshot and export a plain-text report from
the Home screen. The report includes the target model, iOS version, OS build,
execution environment, and the current diagnostic findings. It deliberately
omits the device name, serial number, and UDID. Sharing is initiated by the
user through the native iOS share sheet.

## Security boundary

The registry and report only read and present diagnostic state. They do not
invoke exploits, change system state, install packages, inject code, or
establish persistence. A capability must not be marked available until the
evidence requirements in [RESEARCH_GATES.md](RESEARCH_GATES.md) are met.


## Exact-build compatibility assessment

The compatibility service compares three fields as an exact tuple: hardware
machine identifier, iOS marketing version, and Darwin OS build. Missing build
metadata returns **Requires validation**. A record for another hardware model
cannot match. A record for the same model and iOS version but a different build
is rejected. Matching evidence remains **Requires validation** until it is
explicitly marked as independently validated.

The production provider starts with an empty evidence catalogue. Test fixtures
exercise the matching rules but are not shipped as production evidence. Adding
a record is a maintainer research action and must satisfy the evidence gates in
[RESEARCH_GATES.md](RESEARCH_GATES.md).

## Local research-lead library

The Evidence screen stores research leads locally using app preferences. Each
entry requires a hardware identifier, iOS version, OS build, and an HTTPS
source URL. HTTPS validation checks only the URL format; it does not establish
source authenticity or prove an exploit claim. Notes are optional. Entries
remain unverified, can be removed by the user, and are not passed into the
production compatibility provider. This separation prevents a user-added link
from changing the app's reported jailbreak capability.

## Evidence library backups

The library supports a versioned JSON backup. Import accepts only the current
schema, limits input to 2 MB and 1,000 entries, and validates required target
fields plus HTTPS source URLs. Imported records are merged by UUID; existing
records are not overwritten and duplicate IDs are skipped. The backup format
contains research leads only and cannot populate the production compatibility
catalogue or change capability status.

## Research record details and categories

Research leads can be classified as General, Exploit research, Kernel,
Bootchain, Code signing, Bootstrap, Package manager, or Compatibility. A detail
sheet displays the exact target tuple, category, source URL, notes, timestamps,
and the unverified status. These are organizational metadata only. Older local
records and earlier backup entries decode with the General category and use the
original added timestamp as their update timestamp. Categories and timestamps
do not alter compatibility assessment.

## Research review checklist

Each local research lead has a six-item checklist covering exact target/build
confirmation, reproducible procedure, independent review, recovery procedure,
platform-mitigation review, and code provenance/license review. The checklist
is stored with the local record, included in JSON backups, and recorded in the
local change history. Older records decode with every item unchecked.

Checklist values are maintainer-reported tracking notes, not signed attestations
or proof. Even a fully checked checklist leaves the candidate marked
**Requires independent validation** and cannot populate the production
compatibility catalogue or change any capability state.

## Evidence library search

The Evidence screen supports text search across target metadata, notes, and
source URLs, plus category filtering. Filtering changes only the local list
presentation and does not change validation state or compatibility results.

## Editing research leads

Users can edit a saved lead's target metadata, category, source URL, and notes. Updates preserve the record UUID and original creation timestamp while refreshing the update timestamp. The same HTTPS and required-field checks apply. Editing does not validate the source, change the production evidence catalogue, or alter any jailbreak capability state.

## Local change history and storage recovery

The evidence library records local create, update, delete, and backup-import events, retaining at most 200 recent entries. If stored candidate data cannot be decoded, VEXOR preserves the original bytes, surfaces a recovery warning, and blocks ordinary edits and deletions. A valid JSON backup can be imported to restore the library. These mechanisms do not verify research claims or alter exploit compatibility.

## Evidence library integrity audit

The Evidence screen runs a read-only audit over locally saved research leads. It reports duplicate record identifiers, missing target metadata, non-HTTPS sources, empty categories, and repeated exact targets. The audit never edits or deletes records automatically. Findings describe data consistency only; they do not authenticate sources, validate exploit claims, or change the production compatibility catalogue.


## Versioned JSON diagnostic export

The Home screen can save a machine-readable JSON diagnostic report alongside
the existing plain-text share option. JSON schema version 1 includes a report
type, generation timestamp, exact hardware identifier, iOS version, optional
Darwin OS build, execution environment, and diagnostic check results. Each
check uses a stable state label: passed, requires_review, or unavailable.

The JSON payload is assembled from an explicit allowlist rather than encoding
the device snapshot directly. It excludes device name, serial number, and UDID,
and carries explicit read-only limitations and privacy declarations. Schema
and privacy behavior are covered by unit tests. Exporting a report does not
change device state or prove jailbreak compatibility.


## Unified exact-target profile assessment

The Diagnostics screen and Research Roadmap use the same
`TargetProfileAssessmentService`. A target profile matches only when VEXOR is
running on a physical device, the hardware identifier and iOS marketing
version match the configured profile, and a non-empty Darwin OS build string
was read at runtime. Simulator runs, other hardware, other iOS versions, and
missing or whitespace-only build strings remain in the evidence-required
state. This confirms device metadata only; it does not validate an exploit,
kernel primitive, mitigation bypass, or jailbreak.
