# Changelog

## v0.1.0 — initial preview (proposed)

Release candidate; publication date and tag are assigned when published.

### Added

- 13 configuration review platforms, 1,542 documented checks (635 automated including opt-ins, 907 manual-only).
- 105 recurring operational KQL queries for Microsoft Sentinel and Defender XDR, plus 12 threat-specific queries in three archived historical packs.
- Shared query conventions, platform validation records, and a reusable threat-pack generator prompt.

### Corrected before release

- Linux and Windows collector result completeness and default/opt-in isolation.
- MySQL/MariaDB pre/post-query context and result-set checks; HANA result-shape verification.
- Restricted collector-generated database diagnostics, with native client diagnostic caveats.
- Entra Graph pagination identity verification, Sentinel full-UPN guard and Defender expected-device input validation.
- HANA test harness restored to the reviewed version after an integration mismatch.

### Documentation and validation

- Release-wide inventories, navigation and threat-pack creation guidance reconciled with source files.
- Offline regression suites and static review recorded in [release validation](docs/RELEASE_VALIDATION.md). Native platform runtime validation remains incomplete.
- See [release notes](docs/RELEASE_NOTES_v0.1.0.md) for scope and known limitations.
