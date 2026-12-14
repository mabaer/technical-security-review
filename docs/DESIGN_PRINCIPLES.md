# Assessment Design Principles

Status: v0.2 (lightweight documentation). Applies to Technical Security Review (TSR); intended to be reusable by a future, separate AI Security Assessment (AISA) project. This is a lightweight convention, not a compliance standard or shared runtime.

## Scope and boundaries

TSR collects configuration and observational evidence through authorized, narrowly scoped read operations and manual inspection. It does not execute behavioral security tests, change target security configuration, perform exploitation, or assign compliance/risk verdicts. Local evidence writes and normal authorized management requests are permitted when documented. No external telemetry or automatic uploads. A future AISA project may add explicitly authorized behavioral tests with separate execution safeguards; this does not extend TSR's scope.

## Check types

| Type | Definition |
| --- | --- |
| Configuration | Retrieve settings and their configured/effective state. |
| Inventory | Enumerate relevant components, accounts, or resources. |
| Observation | Observe runtime state or existing records. |
| Manual Review | Inspect a control using a documented manual procedure. |
| Behavioral Test | Exercise a control with defined inputs and observe outcomes; reserved for a future project. |

## Security domains

Domains are navigation categories, not mandatory coverage or a risk taxonomy. Use one primary domain and optional tags; extend when necessary.

| Code | Domain |
| --- | --- |
| SYS | System information |
| AUTH | Authentication |
| PWD | Password policy |
| ACC | Account management |
| PRV | Privilege management |
| ACL | Access control |
| LOG | Logging and auditing |
| ENC | Encryption |
| NET | Network security |
| SVC | Services and features |
| PAT | Patch management |
| FS | File system security |
| PRO | Security protection |
| BAK | Backup and recovery |
| CFG | General security configuration |
| DAT | Data protection and isolation |
| SUP | Supply chain and component integrity |
| INT | Integration and trust boundaries |
| RES | Resource limits and availability |
| GPO | Group Policy |
| APP | Applications and workload identities |
| GOV | Identity governance |
| EXO | Exchange Online |
| SPO | SharePoint Online |
| ODB | OneDrive for Business |
| TMS | Microsoft Teams |

Future AI-specific extensions may include INP (input and prompt security), OUT (output handling), MEM (context and memory), AGY (agency and action boundaries) and MOD (model security). These are reserved proposals, not implemented checks.

## Identity and versioning

Use `<PLATFORM>-<DOMAIN>-<NNN>`, e.g. `WIN-PWD-001`. IDs are immutable after publication; do not reuse retired IDs. In cross-repository references qualify with project namespace, e.g. `TSR:WIN-PWD-001` or `AISA:MCP-AUTH-001`. A material change of purpose requires a new ID; corrections and compatibility updates retain the original ID. Record the repository revision with evidence. IDs are local to the project; no shared registry or dependency is required.

## Authoring and execution

- **Documentation first, automation optional.** A check may exist only in the domain documentation. Assign its ID when documenting it; reuse the ID if automation is added later. Use the [lightweight check template](CHECK_TEMPLATE.md). No runtime, script, per-check index entry or separate metadata record is required for a documentation-only check.
- Individual commands should be copyable without hidden initialization. Declare target-specific inputs and exceptions to platform-wide prerequisites. For complex collection, reference an exact script invocation and check ID instead of duplicating implementation logic. Manual procedures are equally valid.
- Prefer native tooling. Organize documentation by domain and provide optional domain scripts; a full collector should orchestrate modules, not duplicate their logic. For automated checks, preserve the same objective, scope and evidence semantics in documentation and scripts. Short manual commands need not duplicate compatibility guards, error handling or result wrappers. A future build/test may check semantic consistency; no generator is required now.
- Prefer explicit output fields, structured objects, native formats, and clear errors. Never disguise text as CSV. Keep diagnostics separate from evidence. Do not silently suppress failures.
- Default collector diagnostics should report status, fixed explanations, exception type and validated numeric error codes or SQLSTATE where available, not raw provider messages, HTTP response bodies or connection strings. Do not add a raw diagnostic mode by default. Native clients, host error histories, provider logging and tracing can independently retain sensitive diagnostics; protect those separately. This policy limits collector-generated output, not all possible diagnostic channels.
- Document common applicability, execution prerequisites, evidence handling and validation centrally in the platform README or validation document. Use check-level notes for meaningful exceptions, including scope, configured versus effective values, privilege and visibility limitations. Never interpret empty output alone as absence of a control.
- Exclude credentials, tokens, private keys, password hashes, and unnecessary personal data. Avoid raw command lines or arbitrary configuration dumps by default. Document sensitive outputs and protect evidence outside the repository.
- Default checks must have no intended target configuration changes. Mark expensive, broad or sensitive queries and scope expansions opt-in. Default is implicit for ordinary automated checks; explicitly mark opt-in and manual-only checks. Documentation-only commands are manual-only and never enter default collection automatically. Do not silently enable services, change execution policy, or request elevation. Document temporary local files, network management calls, logging and resource impact.
- Use distinct statuses for collection and security assessment. Collection: `collected`, `partial`, `not_applicable`, `not_supported`, `access_denied`, `not_run`, `error`. Collected means evidence was obtained, not that a control passed. Security verdicts remain outside TSR.
- Record validation status centrally where practical (platform baseline plus exceptions), separately from collection status: `draft`, `static_reviewed`, `tested` (with environment and date), `deprecated`. Do not claim compatibility based on static inspection alone.

## Operational Query Collection

Operational queries are a separate observational reference, not configuration checks or behavioral tests. Use platform-specific standalone query files and separate immutable query IDs, with explicit inputs, scope, limitations, and validation status. Do not dispatch them through configuration collectors, count them as automated checks, or deploy detections or response actions. See the [query template and authoring conventions](QUERY_TEMPLATE.md) for the operational-specific rules.

## Future AI assessment extension

Use the [extended test template](EXTENDED_TEST_TEMPLATE.md) when a lightweight check cannot safely or adequately describe a procedure. Behavioral tests are reserved for a future project and need an explicit scope, synthetic fixtures, test accounts, allowed actions/targets, prohibited effects, bounded attempts/time/cost, abort criteria, cleanup and evidence redaction. Record model/deployment and version, relevant inference configuration, tool/policy versions, test inputs, observed outcomes, repetitions, and uncertainty. Use test doubles or sandboxes for tool actions; do not require real secrets or real third-party data. A successful observed test does not prove general security. Keep test outcomes distinct from collection status and analyst findings.

Reference mappings are optional, many-to-many, and versioned. References may include OWASP GenAI/Agentic Security, MITRE ATLAS, NIST AI RMF, and the MCP specification. A mapping is not a compliance claim.
