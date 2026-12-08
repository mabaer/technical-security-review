# Check template

Status: proposed v0.1. Copy the following section into the platform's domain document. Keep it short; use `Not applicable` for fields that do not apply. Do not invent compatibility or validation claims.

---

## PLATFORM-DOMAIN-000 — Descriptive title

**Objective:** What evidence is needed and why?

| Property | Value |
| --- | --- |
| Type | Configuration / Inventory / Observation / Manual Review |
| Applicability | Product, versions, role and conditions; unknowns explicitly marked |
| Scope | Target and configuration layer (e.g. local host, instance, database, tenant) |
| Execution | Shell/client, connection context, required tools and inputs |
| Privileges | Minimum known privileges; specify visibility constraints |
| Operational impact | Read-only intent; local writes, logs, network calls and resource costs |
| Execution mode | Default / Opt-in / Manual |
| Evidence sensitivity | Relevant sensitive fields and handling |
| Validation | Draft / Static reviewed / Tested (environment and date) |

### Command or procedure

```text
<standalone command(s) or explicit manual steps>
```

### Evidence and review considerations

Describe output format, fields, meaning, configured/effective differences, and questions for the analyst. Distinguish missing data from evidence of absence. Do not assign an automatic risk rating.

### Limitations and errors

Explain incomplete visibility, version-specific behavior, errors and unsupported cases. Identify any opt-in follow-up.

### References

- Official product documentation (version if relevant)
- Optional versioned control/risk mappings

---

## Future behavioral-test extension (not used by TSR)

In addition to the applicable core fields, specify:

- Preconditions, isolated environment, synthetic fixtures, test identities and authorization.
- Security property / hypothesis and expected behavior (not an assumption of compliance).
- Test procedure, inputs, allowed actions and explicit prohibited effects.
- Observation points, actual outcome and evaluation criteria; distinguish inconclusive outcomes.
- Bounded attempts, timeout, cost ceiling, stop conditions, cleanup and evidence redaction.
- Reproducibility: deployment/model and versions, relevant parameters, policy/tool versions, number of attempts and variation.

Use a separate result record for execution status, observed outcome and analyst conclusion. AISA may use these fields later without changing TSR's scope.
