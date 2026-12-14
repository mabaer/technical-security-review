# Technical Security Review v0.1.0 — Initial Preview

Proposed GitHub pre-release. This document describes the candidate baseline, not a published tag or a production-validated product.

## What's included

- **Security Review:** 13 configuration review platforms, 1,542 documented checks; 635 automated (including opt-in), 907 manual-only. Evidence collection, not compliance scoring or remediation.
- **Operational Query Collection:** 117 KQL queries (66 templates and 51 ready-to-run). Sentinel: 62 (55 recurring, 7 threat-specific); Defender XDR: 55 (50 recurring, 5 threat-specific). All static-reviewed; no native execution claim.
- **Threat packs:** MOVEit Transfer, SolarWinds/SUNBURST and WannaCry; all archived historical reference packs, not a maintained intelligence feed. Includes the [generator prompt](../SIEM/threat-packs/TSR_Threat_Pack_Generator_Prompt.md).
- QA corrections for collector completeness, database connection and evidence integrity, diagnostic privacy, Graph pagination and query input validation.

## Getting started

Choose the relevant [configuration platform](../README.md#release-inventory) or [operational query collection](../SIEM/README.md#operational-query-collection). Review scope, permissions, compatibility, parameters and platform validation before any execution. Use explicitly authorized targets and a non-production environment wherever possible. Store results outside Git. No unified runner, automated remediation or automated threat intelligence refresh is included.

## Validation and known limitations

See the [release validation summary](RELEASE_VALIDATION.md) and each platform's validation record. Native PowerShell (latest changed scripts), database/SAP engines, authenticated cloud/directory environments and native KQL testing remain incomplete. Offline synthetic tests do not establish native provider behavior or production compatibility. Empty, partial, denied or unsupported results do not prove absence or compliance. Historical indicators may be obsolete or benignly reused. Collector diagnostics are restricted where implemented, but native clients and other host/provider channels may retain sensitive information.

The repository is a best-effort reference without a promised support or review cadence. See the [security policy](../SECURITY.md) and [MIT license](../LICENSE).

## Next priorities

Native regression and lab validation, documented compatibility evidence, targeted fixes, and source-backed threat pack additions as appropriate. No further platform or release-date commitment.

## Publishing checklist (maintainer)

1. Merge the documentation delta after confirming all QA fixes and the HANA harness restoration are present.
2. Review the final diff and run applicable offline tests from the release commit.
3. Create tag `v0.1.0` on that commit and publish a GitHub Release marked **pre-release**, using this document as the release description (remove candidate-only wording as appropriate).
4. Record the commit and actual publication date; use GitHub's full source archive or publish a full archive with a checksum. The consolidation delta itself is not a standalone distribution.

No tag, commit, asset upload or GitHub publication is performed by this package.
