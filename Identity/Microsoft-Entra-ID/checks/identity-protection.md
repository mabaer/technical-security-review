# Identity Protection

**Scope and prerequisites:** Microsoft Entra ID commercial cloud, approved workforce tenant. All checks are manual-only. Independently verify the tenant GUID and read-only access before reviewing existing sanitized owner evidence or authorized portal views. Use least-privilege roles and relevant licensing; do not activate roles, switch tenants, edit settings, export raw logs, initiate tests or access additional systems. If safe viewing is unavailable, stop and request existing sanitized evidence. Keep evidence outside the repository; record revision, UTC, approved scope, collection status, period and visibility limitations. Empty, denied, unavailable or incomplete evidence is not proof of security.

## ENTRA-PRO-001 — Identity Protection Entitlement and Visibility

Review available risk-detection and investigation features.

```text
Correlate ENTRA-SYS-004 with existing ID Protection dashboard and licensing evidence. Identify availability of user risk, sign-in risk, risk detections and supported workload identity risk reports.
```

**Notes:** Manual-only. Tenant scope. Feature availability, visibility and licensing are distinct from an absence of risk. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Full user risk features generally require Entra ID P2; workload identity risk reports require applicable Workload Identities Premium licensing.

**References:** [Microsoft Learn — how-to-deploy-identity-protection](https://learn.microsoft.com/en-us/entra/id-protection/how-to-deploy-identity-protection), [Microsoft Learn — concept-workload-identity-risk](https://learn.microsoft.com/en-us/entra/id-protection/concept-workload-identity-risk)

## ENTRA-PRO-002 — User Risk-Based Conditional Access

Review configured responses to user risk.

```text
In Entra ID > Conditional Access > Policies, inspect approved user-risk policies for enforcement state, risk levels, population scope, exclusions, grant controls and remediation prerequisites. Compare with ENTRA-ACL-004 and ENTRA-ACL-005.
```

**Notes:** Manual-only. Tenant scope. Do not modify policies, confirm compromise or trigger remediation. Report-only does not enforce controls. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Entra ID P2 generally required for risk-based Conditional Access.

**References:** [Microsoft Learn — howto-identity-protection-configure-risk-policies](https://learn.microsoft.com/en-us/entra/id-protection/howto-identity-protection-configure-risk-policies), [Microsoft Learn — concept-identity-protection-policies](https://learn.microsoft.com/en-us/entra/id-protection/concept-identity-protection-policies)

## ENTRA-PRO-003 — Sign-In Risk-Based Conditional Access

Review configured responses to sign-in risk.

```text
Inspect approved sign-in-risk policies for state, risk levels, target resources, included populations, exclusions and grant/session controls. Compare the policy intent with existing approved evaluation evidence.
```

**Notes:** Manual-only. Tenant scope. No test sign-ins or risk simulation. User risk and sign-in risk are separate conditions. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Entra ID P2 generally required.

**References:** [Microsoft Learn — howto-identity-protection-configure-risk-policies](https://learn.microsoft.com/en-us/entra/id-protection/howto-identity-protection-configure-risk-policies), [Microsoft Learn — concept-identity-protection-policies](https://learn.microsoft.com/en-us/entra/id-protection/concept-identity-protection-policies)

## ENTRA-PRO-004 — Risk Policy Migration and Legacy Dependencies

Review migration evidence for retired legacy risk policy paths.

```text
Obtain existing owner evidence that legacy ID Protection user-risk and sign-in-risk policies were migrated to supported Conditional Access policies. Verify the current enforcement state and population coverage in the approved tenant against the migration record.
```

**Notes:** Manual-only. Tenant scope. Microsoft announced retirement of the legacy risk policies for 1 October 2026; verify current service documentation and observed tenant state. Do not rely on an obsolete policy screen or edit policies. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Entra ID P2 generally required.

**References:** [Microsoft Learn — howto-identity-protection-configure-risk-policies](https://learn.microsoft.com/en-us/entra/id-protection/howto-identity-protection-configure-risk-policies), [Microsoft Learn — concept-identity-protection-policies](https://learn.microsoft.com/en-us/entra/id-protection/concept-identity-protection-policies)

## ENTRA-PRO-005 — Existing Risk Detection and Investigation Evidence

Review visibility and timeliness of risk triage.

```text
Use existing sanitized ID Protection summaries for an approved period: reported risk categories, unresolved case age bands, investigation ownership and visibility gaps. Compare with response objectives and existing sign-in coverage.
```

**Notes:** Manual-only. Tenant scope. No raw risk records, user names, locations, IPs, detection details or risk-state modifications. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Feature-level licensing and reporting access apply; full user risk details generally require P2.

**References:** [Microsoft Learn — how-to-deploy-identity-protection](https://learn.microsoft.com/en-us/entra/id-protection/how-to-deploy-identity-protection), [Microsoft Learn — reference-reports-data-retention](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/reference-reports-data-retention)

## ENTRA-PRO-006 — Risk Remediation and Exception Governance

Review the documented process for resolving risky identities.

```text
Review existing evidence of supported self-remediation prerequisites, analyst escalation, emergency access exceptions, closure approval and follow-up. Compare aggregate outcomes against the approved response policy.
```

**Notes:** Manual-only. Tenant scope. No password reset, session revocation, dismissal, compromise confirmation or remediation action. Existing closure evidence does not establish that compromise was eradicated. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Entra ID P2 generally required for full risk remediation features.

**References:** [Microsoft Learn — concept-identity-protection-policies](https://learn.microsoft.com/en-us/entra/id-protection/concept-identity-protection-policies), [Microsoft Learn — how-to-deploy-identity-protection](https://learn.microsoft.com/en-us/entra/id-protection/how-to-deploy-identity-protection)

## ENTRA-PRO-007 — Identity Risk Notification Coverage

Review existing risk notification and escalation arrangements.

```text
Use approved ID Protection notification settings or owner evidence to verify notification categories, risk thresholds, responsible role or team, escalation path and evidence of delivery during the approved period.
```

**Notes:** Manual-only. Tenant scope. Do not record recipient addresses or send notifications. Configuration is not proof of alert delivery. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Verify the applicable ID Protection notification entitlement.

**References:** [Microsoft Learn — how-to-deploy-identity-protection](https://learn.microsoft.com/en-us/entra/id-protection/how-to-deploy-identity-protection)

## ENTRA-PRO-008 — Workload Identity Risk Protection

Review workload-specific risk coverage and response policy.

```text
Correlate ENTRA-APP-002 and ENTRA-APP-009 with existing workload-risk report summaries and approved workload Conditional Access policies. Review supported service principal scope, risk-based blocking where applicable, exclusions, investigation and credential rotation governance.
```

**Notes:** Manual-only. Tenant scope. User-targeted policies do not cover service principal calls. Verify supported workload types; do not assume managed identities have identical support. No credential retrieval or risk simulation. No API permission required by TSR; use existing authorized read-only portal access or sanitized owner evidence. Licensing: Applicable Workload Identities Premium licensing for risk reporting and workload Conditional Access.

**References:** [Microsoft Learn — concept-workload-identity-risk](https://learn.microsoft.com/en-us/entra/id-protection/concept-workload-identity-risk), [Microsoft Learn — howto-identity-protection-configure-risk-policies](https://learn.microsoft.com/en-us/entra/id-protection/howto-identity-protection-configure-risk-policies)
