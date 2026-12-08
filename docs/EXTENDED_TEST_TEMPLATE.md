# Extended test template

Status: v0.2. Optional extension to the [lightweight check template](CHECK_TEMPLATE.md), intended for complex reviews and a future AI Security Assessment (AISA) project. Active behavioral testing is outside the scope of Technical Security Review (TSR). This template does not authorize or implement such tests.

## PLATFORM-DOMAIN-000 — Test title

**Objective:** Security property or hypothesis; what evidence the test is intended to establish.

| Property | Value |
| --- | --- |
| Type | Configuration / Inventory / Observation / Manual Review / Behavioral Test (future AISA only) |
| Applicability and scope | Product/version, role, target, deployment or tenant; authorized boundaries |
| Execution and privileges | Tools, connection context, identities, permissions and inputs |
| Operational impact and mode | Side effects, resource costs; Default / Opt-in / Manual |
| Evidence sensitivity | Sensitive fields, redaction and handling |
| Validation | Draft / Static reviewed / Tested (environment and date) |

### Preconditions and safeguards

Specify authorized targets, isolated environment, synthetic fixtures, test accounts, allowed actions and explicit prohibited effects. Set bounds for attempts, duration, cost and resource consumption. Define stop conditions, cleanup and evidence redaction. Use mock tools or sandboxes where actions could affect external systems. Do not require real secrets or real third-party data.

### Command or procedure

```text
Standalone commands or explicit procedure; define test inputs where relevant.
```

### Expected behavior and evaluation criteria

State expected observations, observation points, evidence requirements and criteria for supported, contradicted or inconclusive outcomes. For behavioral tests, record actual behavior separately and avoid treating a single successful test as proof of general security.

### Limitations and errors

Document visibility constraints, known dependencies, failure modes, uncertainty and follow-up checks.

### Reproducibility and result record

Record target context, repository revision, timestamp, identity/privileges, tool versions and execution/collection status. For AI tests, also record model and deployment version, inference settings, relevant policy/tool versions, synthetic inputs, number of attempts and observed variation. Separate collection status, observed test outcome and analyst conclusion. Do not commit raw sensitive evidence.

### References

Official product documentation and optional versioned control or threat mappings (not a compliance claim).
