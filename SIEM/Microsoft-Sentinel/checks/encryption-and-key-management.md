# Encryption and Key Management

[Domain script](../scripts/encryption-and-key-management.ps1) | [Shared scope guard](../scripts/_common.ps1)

**Scope and prerequisites:** Microsoft commercial cloud; supported PowerShell 7 and Az.Accounts loaded in a dedicated trusted process with a caller-established Azure context for one authorized tenant, subscription and Sentinel Log Analytics workspace. Independently verify the GUIDs and full ARM workspace resource ID (replace the examples). The helper requires AzureCloud and the commercial ARM endpoint, verifies active tenant/subscription/account context before and after each read, and checks the returned resource ID and type against the approved workspace. This is SDK context and resource identity validation, not independent token validation. Do not switch context, auto-login, consent, activate roles, install modules or use HTTP/debug tracing; do not change context concurrently. Automated checks use fixed ARM GET endpoints and emit selected metadata only. The workspace response is retrieved in process; never export the raw object. All remote automated checks require `Microsoft.OperationalInsights/workspaces/read` at the named workspace plus any additional read actions below. No log-query or data-plane permissions are required. Singleton requests reject continuation metadata. Never follow linked resource IDs. Only the opt-in table inventory uses bounded pagination on the fixed workspace table endpoint; unsupported continuation shapes fail closed. No other listing is performed by these modules. No extra TSR retries; the caller owns SDK timeout/retry behavior and should stop on throttling or errors. Normal management requests, resource use and logging may occur. Default execution selects only default checks; explicit `-CheckId` selects approved automated checks including opt-in. Errors stop the module; record remaining checks as not run. Empty results, null values, access denial, missing licensing or unsupported metadata are not evidence of security. Manual checks use existing sanitized owner evidence or read-only portal views filtered to the approved scope; higher, cross-workspace, tenant-wide or external scopes require separate approval. Prefer the Defender portal for Sentinel configuration and Azure resource views for Azure-native settings where applicable. Never edit, save, activate, test, execute queries or playbooks, retrieve keys, customer data or publish assessment output. Record repository revision, UTC, approved scope, collection status and limitations; protect evidence outside the repository. See [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence) and [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles).

Run `.\SIEM\Microsoft-Sentinel\scripts\encryption-and-key-management.ps1 -ExpectedTenantId 00000000-0000-0000-0000-000000000001 -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel` for default checks. For an individual check use the invocation below.

## SENTINEL-ENC-001 — Workspace Query Management CMK Requirement

Read the workspace flag requiring customer-managed storage for query management.

```powershell
.\SIEM\Microsoft-Sentinel\scripts\encryption-and-key-management.ps1 `
    -ExpectedTenantId 00000000-0000-0000-0000-000000000001 `
    -ExpectedSubscriptionId 00000000-0000-0000-0000-000000000002 `
    -ExpectedWorkspaceResourceId /subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel `
    -CheckId SENTINEL-ENC-001
```

**Notes:** Workspace scope. This is not a workspace-wide encryption or CMK status indicator. Missing metadata is unknown. Verify linked storage configuration separately. **Permissions:** Microsoft.OperationalInsights/workspaces/read. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — get](https://learn.microsoft.com/en-us/rest/api/loganalytics/workspaces/get?view=rest-loganalytics-2023-09-01), [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/customer-managed-keys)

## SENTINEL-ENC-002 — Analytics Tier Encryption Model

Review the encryption model for the applicable Analytics tier.

```text
Review approved architecture and existing sanitized owner evidence identifying Microsoft-managed encryption and any customer-managed key requirements for the selected workspace.
```

**Notes:** Manual-only. Workspace scope. Do not infer CMK from a workspace flag or assume every feature is covered. No key access. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/customer-managed-keys), [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/sentinel/customer-managed-keys)

## SENTINEL-ENC-003 — Dedicated Cluster and CMK Association

Review the workspace’s approved dedicated cluster and customer-managed key association.

```text
Request existing workspace-to-cluster association and cluster encryption configuration evidence, including key reference category and provisioning state. Verify scope with the cluster owner.
```

**Notes:** Manual-only. Workspace scope. Do not follow cluster or Key Vault IDs, read key material or change cluster linkage. Dedicated cluster CMK does not imply data lake CMK. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/customer-managed-keys), [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/sentinel/customer-managed-keys)

## SENTINEL-ENC-004 — Sentinel Feature-Specific CMK Coverage

Review whether configured CMK applies to required Sentinel features.

```text
Compare approved Sentinel CMK architecture and onboarding evidence with documented service-specific coverage for applicable features, including UEBA and stored configuration. Record exceptions.
```

**Notes:** Manual-only. Workspace scope. Do not re-onboard or change CMK settings. Distinguish service-specific storage from Log Analytics storage. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/sentinel/customer-managed-keys)

## SENTINEL-ENC-005 — Data Lake Encryption Applicability

Review the encryption model for the Sentinel data lake.

```text
Review data lake onboarding state, approved encryption requirements and current Microsoft support guidance. Record whether requirements can be met and approved exceptions.
```

**Notes:** Manual-only. Workspace scope. Microsoft documentation currently states CMK is not supported for data stored in the Sentinel data lake; recheck current feature support. Do not infer analytics CMK extends to lake storage. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — sentinel-lake-onboarding](https://learn.microsoft.com/en-us/azure/sentinel/datalake/sentinel-lake-onboarding), [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/sentinel/customer-managed-keys)

## SENTINEL-ENC-006 — Key Custody and Administrative Separation

Review customer-managed key access and ownership where applicable.

```text
Request existing sanitized evidence of Key Vault authorization, cluster identity access, key ownership and separation of key administration from workspace administration. Cross-reference Azure ENC and ACL domains.
```

**Notes:** Manual-only. Workspace scope. No Key Vault queries, key operations, secret retrieval or changes; separately authorize the vault owner review. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/customer-managed-keys), [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/sentinel/customer-managed-keys)

## SENTINEL-ENC-007 — Key Rotation and Recovery Dependencies

Review safeguards against CMK-related loss of availability.

```text
Review approved key rotation, version handling, soft delete and purge protection, emergency recovery and key-access monitoring evidence. Record recovery dependencies and accountable owners.
```

**Notes:** Manual-only. Workspace scope. Do not rotate, disable, revoke or recover keys; do not test loss of key access. CMK loss can affect data availability. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/sentinel/customer-managed-keys), [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/customer-managed-keys)

## SENTINEL-ENC-008 — Transport Protection for Ingestion and Query

Review TLS and private transport configuration across telemetry paths.

```text
Compare approved source-to-workspace and query-client transport evidence with ACL-002, INT-007 and applicable private endpoint design. Identify TLS termination and separately controlled hops.
```

**Notes:** Manual-only. Workspace scope. No TLS handshakes, network probing or endpoint calls. Public network access configuration alone does not establish TLS enforcement. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — best-practices-security](https://learn.microsoft.com/en-us/azure/azure-monitor/best-practices-security), [Microsoft Learn — data-collection-endpoint-overview](https://learn.microsoft.com/en-us/azure/azure-monitor/data-collection/data-collection-endpoint-overview)

## SENTINEL-ENC-009 — Export and Linked Storage Encryption

Review encryption requirements for exported logs and linked query storage.

```text
Request existing destination-owner evidence of storage encryption, key ownership, retention and access controls for exports and linked query storage. Correlate with ENC-001 and DAT-005.
```

**Notes:** Manual-only. Workspace scope. No data-plane reads, key retrieval or automatic destination discovery. Workspace encryption does not establish encryption at every destination. **Permissions:** Existing sanitized owner evidence or authorized read-only access to the named configuration; no privilege expansion. Confirm feature and licensing applicability.

**References:** [Microsoft Learn — customer-managed-keys](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/customer-managed-keys), [Microsoft Learn — logs-data-export](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/logs-data-export)
