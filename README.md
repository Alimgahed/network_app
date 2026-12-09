# Network Monitor

Flutter desktop application for monitoring network links with ICMP probes, outage alerts, local history, and Arabic/English interfaces.

## Monitoring

- Bounded scheduler: at most 8 simultaneous probes by default; configurable from 1 to 32.
- One probe per link at a time. Editing an address or interval reschedules the target; results from an outdated configuration are discarded.
- Pause/resume individual links from the link menu, or stop the whole engine in Settings.
- Live status reflects the latest probe. Outage alerts require 3 consecutive failures and recovery alerts require 2 consecutive successes by default. Both thresholds are configurable.
- Existing open outages are reconciled after restart. Only one open outage is allowed per link.
- Execution errors (for example, permission failures) appear in engine health rather than being stored as network outages.
- Results become stale after three configured intervals plus 20 seconds without a completed sample. Stale and paused links are not counted as currently reachable.
- Monitoring runs while the desktop application is running; this is not an OS background service.

## History and diagnostics

- The dashboard and settings show active/queued probes, completed checks, errors, and the last completed check.
- Details include a bounded 120-sample latency chart, probe failure rate, latency range, and mean absolute variation between adjacent successful samples. These are ICMP sample statistics, not measurements of application traffic.
- The success percentage is calculated over the last 500 measured probes, not a time-based SLA. With no measurements it displays an em dash.
- Events are searched in SQLite and displayed in pages of 50.
- Raw ping history is cleaned hourly, keeping the most recent 10,000 rows per link by default. This limit can be changed in Settings. Events and outage records are preserved.
- Link CSV export follows the current list filters. CSV cells are quoted and spreadsheet formula prefixes are neutralized.
- Diagnostics export contains version, OS name, timestamps, and engine counters. It excludes passwords, target names/addresses, and raw error messages.
- Continuous ping output is capped at 500 lines/64 KiB and stops after 10 minutes. Closing diagnostic dialogs terminates the child process. IPv4 and IPv6 commands and trace TTL flags are platform-specific.

## Outage email

Edit a link to save its branch name and LL Order, station name and LL Order, and location (the existing site field). LL Order identifiers are stored as text, preserving leading zeroes. Existing links are not populated with example data. The station fields may both be empty for branch-only links.

The link menu's email action reloads the saved link, previews the recipient, subject and Arabic letter, and lets the operator edit missing details before sending. Branch name, branch LL Order and location are required. A station name requires its corresponding LL Order and vice versa. Cancelling the preview sends nothing.

The Arabic letter uses the supplied wording and the fixed headquarters contact, م/ هشام — 01010394999. It is sent from `miniawater9@gmail.com` to `psupport@te.eg` through Gmail SMTP with SSL on port 465. CC recipients are `h.elgepaly@yahoo.com`, `asmaariad883@gmail.com`, and `taha.ahmed@hcww.com.eg` (each included once). These recipients are shared across all links. Per-link outage emails contain the letter itself, without the generic machine/OS footer.

## Backups and restore

Backups use SQLite `VACUUM INTO` to create a consistent snapshot. An existing destination is replaced only after a new snapshot is complete.

Restore validates the database and expected schema, saves a recovery snapshot in the application support directory, and replaces table contents inside a transaction. Invalid input or a failed copy rolls the transaction back. The existing connection stays usable, and previously running monitoring resumes without restarting the application. Keep recovery files until the restored data has been checked.

Schema version 5 retains the indexes, foreign-key enforcement and per-link pause state, and adds branch/station names and LL Order identifiers. Upgrades repair orphan rows and duplicate open outages left by older versions. Backups from schema versions 1–5 are accepted; newer or unrelated databases are rejected.

The SMTP app password remains unchanged in this update, as requested. Tests do not send email.

## Development

Use a Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`.

```sh
flutter pub get
flutter gen-l10n
dart run build_runner build
flutter analyze
flutter test
flutter build macos --debug
```

The tests use temporary/in-memory databases and fake network probes. Coverage includes migrations from schemas 1–4, foreign-key cleanup, settings preservation, pause/resume, scheduling limits, cancellation, restart recovery, alert confirmation, retention, invalid backups and transactional rollback, event pagination, command deadlines, parsers, exports, and Arabic/English layouts.

`test/performance_test.dart` reports aggregate-query timings for 100 links and 100,000 samples. Timings are diagnostics, not hard assertions. Real CPU/memory and frame-time profiling should use a profile build with the expected deployment size; synthetic database timings are not UI frame timings.

## Further extensions

Separate projects remain for an OS service/remote monitoring worker, TCP/HTTP/DNS checks, scheduled maintenance windows, notification escalation, CSV import, and time-based SLA reports with explicitly defined observation gaps. These are not enabled by this update.

### Interface and restore compatibility

The interface uses a shared blue/navy light theme with Arabic RTL and English LTR layouts. Navigation switches between a full sidebar, compact sidebar, and bottom navigation. Settings uses two columns on wide screens. Dashboard metrics remain derived from existing providers; unavailable availability/latency values are omitted.

macOS Debug/Profile and Release entitlements include user-selected file read/write access for restore, backup, and export dialogs. Legacy schema 1–2 restores omit orphan history for deleted links, matching the schema-3 migration, and consolidate duplicate open outages. The source backup is unchanged; a recovery snapshot is saved before replacing live data. Current-schema backups with broken references still fail transactionally.

### Outage email data

Outage letters use the existing link name and site directly. Explicit `LL Order:` values are recovered from existing notes into missing LL Order fields on database open and restore; existing identifiers are never overwritten. Ambiguous lines and 3G orders are not inferred as leased-line identifiers. The preview can include another saved link/station and returns the exact previewed draft for sending. Incomplete drafts remain visible with missing-field warnings and sending disabled. No email is sent by tests.
