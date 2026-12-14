# SAP AS ABAP Security Review

Configuration and observational evidence for authorized SAP AS ABAP assessments. This collection targets classic SAP NetWeaver AS ABAP 7.52 and ABAP Platform-based on-premises deployments, including SAP S/4HANA. Private edition is conditional on customer access and contractual scope. **Implemented for v0.1.0 preview; static review only; SAP GUI navigation and live system validation remain pending.** See [VALIDATION.md](VALIDATION.md).

All checks are manual-only. Use existing authorized SAP GUI display access or existing sanitized owner evidence. No scanner, exploit toolkit, remediation tool, compliance verdict or automated collector is provided.

## Security domains

| Domain | Documentation | ID prefix | Manual |
| --- | --- | --- | ---: |
| System Information | [Checks](checks/system-information.md) | `SAPABAP-SYS` | 6 |
| Security Configuration | [Checks](checks/security-configuration.md) | `SAPABAP-CFG` | 8 |
| Authentication | [Checks](checks/authentication.md) | `SAPABAP-AUTH` | 8 |
| Password Policy | [Checks](checks/password-policy.md) | `SAPABAP-PWD` | 9 |
| User Management | [Checks](checks/user-management.md) | `SAPABAP-ACC` | 8 |
| Authorization Management | [Checks](checks/authorization-management.md) | `SAPABAP-PRV` | 11 |
| Client Security | [Checks](checks/client-security.md) | `SAPABAP-DAT` | 7 |
| Logging and Auditing | [Checks](checks/logging-and-auditing.md) | `SAPABAP-LOG` | 12 |
| Encryption | [Checks](checks/encryption.md) | `SAPABAP-ENC` | 10 |
| Network Security | [Checks](checks/network-security.md) | `SAPABAP-NET` | 9 |
| RFC and Integration Security | [Checks](checks/rfc-and-integration-security.md) | `SAPABAP-INT` | 13 |
| Transport Management | [Checks](checks/transport-management.md) | `SAPABAP-SUP` | 8 |
| Security Protection | [Checks](checks/security-protection.md) | `SAPABAP-PRO` | 11 |
| Patch and Security Note Management | [Checks](checks/patch-and-security-note-management.md) | `SAPABAP-PAT` | 9 |
| **Total** | **129 documented** | **0 automated** | **129** |

## Common prerequisites and safeguards

- Use a trusted repository revision and an existing authorized SAP GUI session with display-only access. Verify the approved system identity against the inventory, including SID, client, application server/instance and assessment identity or role as applicable. SID alone is not unique. Do not grant privileges, switch clients or instances, open new sessions or remotely log on for collection.
- Read each check's prerequisites and Notes before opening a transaction. A transaction name does not guarantee read-only behavior. Only use a confirmed safe display path; some screens contain change, activation, refresh, execution or remote navigation actions. If scope, display behavior or side effects are uncertain, stop and request existing sanitized owner evidence. Do not enter change mode even if no save is planned.
- Use only explicitly bounded standard read-only report executions where the check permits them (for example selected SUIM reports). Do not run broad or unfiltered reports, generate profiles, perform user comparison, activate services, create jobs, install reports, enable GUI scripting or run authorization, authentication, connection or vulnerability tests.
- No new connections to other systems, SAP support services, databases or external components from the assessed target. Explicitly approved system-level local management displays may involve internal management requests (see `SAPABAP-SYS-005`); this is not permission for remote logons or arbitrary RFC calls. If the behavior is uncertain, use owner evidence. STMS, SM21 and browser-based administration require particular care. Do not refresh transport queues, audit filters, ACLs, security recommendations or patch status.
- Never retrieve password material, password history, hashes, tokens, private keys, raw secure-store entries, arbitrary table contents, full profiles, raw ACLs or unrelated personal/business data. Retain only the named evidence fields. Normal local processing, logging and resource usage can occur; bounded evidence collection is not a guarantee of zero side effects.
- Parameter availability, menu labels, authorization objects, client visibility and configuration semantics depend on the installed product, support package, kernel and enabled features. Use release-specific documentation and record actual field names, units and sources; never substitute an assumed default for unavailable evidence.

## Scope

| Scope | Meaning and boundaries |
| --- | --- |
| System | ABAP system-wide or cross-client metadata; requires explicit system authorization, even when displayed from one client. |
| Instance | Approved application server/instance and its runtime or profile context; values can differ between instances. |
| Client | Approved logical ABAP client, not a separate database. A client-scoped objective does not authorize a system-wide display. |
| Connection | Current session or explicitly approved communication path/destination configuration, according to the check. It does not authorize opening a new connection. |
| Landscape | Multiple systems, transport domains or shared infrastructure; separate explicit authorization is required. Prefer existing owner evidence. |

Combined scopes in check notes describe the necessary evidence contexts, not an instruction to expand scope. For example, a user policy assignment is client-specific, but corresponding profile parameter evidence is instance-specific. A transport domain or central monitoring service is not automatically included in a system review. Collect evidence for another approved context separately through the owner's existing authorized process; the checks do not switch context or automate discovery.

## Manual collection overview

For a targeted review, select the relevant IDs from the domain files. For a broader review, use the following order as a navigation guide, not an instruction to execute every procedure:

| Stage | Domains | Purpose |
| --- | --- | --- |
| 1 | SYS, CFG | Confirm context, inventory, effective and saved settings. |
| 2 | AUTH, PWD, ACC, PRV | Correlate authentication, user policy, account state and assigned authorization evidence. |
| 3 | DAT, LOG | Review client boundaries, audit settings and bounded historical evidence. |
| 4 | ENC, NET, INT | Review cryptographic policy, listeners, service requirements and integration trust. |
| 5 | SUP, PRO, PAT | Review transport integrity, application protections and applicable security corrections. |

1. Agree on the authorized system/client/instance, allowed report filters, selected objects, evidence period and owner-evidence boundaries. Identify unavailable features and any separately approved infrastructure.
2. Start with `SAPABAP-SYS-001` through `SAPABAP-SYS-003` as applicable. Use `SAPABAP-CFG-001` as the reusable pattern for named RZ11 parameters, not for unrestricted parameter discovery. Stop if target identity or scope cannot be confirmed.
3. Review the chosen individual procedures. Distinguish current values, saved configuration, assigned policies and historical records. Obtain existing sanitized owner evidence where instructed or where a safe scoped display cannot be confirmed. Reuse earlier observations only when context, scope and observation time remain relevant.
4. Record collection status per check and applicable context. Record coverage gaps instead of widening scope. Correlate related checks offline; do not activate controls or generate events to validate evidence.

There is no `collect-all` script, GUI scripting requirement, ABAP report, RFC client or additional dependency. The domain documentation is the source of truth for check IDs. A separate per-check registry is unnecessary.

## Evidence and interpretation

Record check ID, UTC collection time, repository revision, approved scope, SID or alias, client, instance, role/identity alias and connection/landscape alias where relevant. Include installed product/kernel version, evidence source (local display or owner evidence), source observation date, selection/filter and result coverage, named values and units, and limitations. Keep evidence and diagnostics in approved storage outside the repository. Do not retain full screens or unrestricted exports; sanitize owner artifacts before use.

Use the shared collection statuses: `collected`, `partial`, `not_applicable`, `not_supported`, `access_denied`, `not_run`, `error`. Collected means evidence was obtained, not that a control passed. A missing field, denied access, empty result or outdated owner artifact cannot establish absence or compliance. Mark partial coverage explicitly and distinguish inapplicable features from unavailable or unverified evidence.

Important correlations:

- RZ10 saved profiles versus RZ11 effective values and approved instance coverage (CFG); assigned security policies versus instance defaults (AUTH/PWD/ACC).
- Role assignments, generated profiles and effective authorization evidence (PRV); SCC4 client settings versus SE06 system changeability and transport policy (DAT/CFG/SUP).
- Saved audit profiles, effective filters, storage and actual existing events (LOG); gateway logging (INT) and central monitoring (LOG).
- SNC authentication versus data protection (AUTH/ENC/INT); HTTPS configuration, TLS termination, service activation and authorization (ENC/NET/INT). Gateway ACLs are in INT; transport-specific permissions are in SUP.
- HTTP session controls, virus scanning configuration versus existing operational evidence (PRO); inventory, running component versions, note implementation/processing status and alternative corrections (SYS/ENC/PAT).

These are evidence relationships, not claims of effective enforcement. No live security testing is part of TSR.

## Applicability and limitations

AS Java, SAP S/4HANA Cloud Public Edition and SAP HANA database administration are outside this collection. Host OS, database, external proxies, SAProuter, central services and other systems are only referenced through separately authorized existing evidence where a check requires it; their full configuration reviews are separate. Optional features and release-specific transactions may not exist. See [VALIDATION.md](VALIDATION.md) for the intended baseline and pending validation.

See the [design principles](../../docs/DESIGN_PRINCIPLES.md), [check template](../../docs/CHECK_TEMPLATE.md) and [security policy](../../SECURITY.md).
