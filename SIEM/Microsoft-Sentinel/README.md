# Microsoft Sentinel Security Review

Configuration evidence collection for one authorized Microsoft Sentinel Log Analytics workspace in the commercial Azure cloud. Uses PowerShell 7 and Az.Accounts for Azure Resource Manager (ARM) reads. Operational log queries are separate from configuration review: [62 queries](queries/README.md) (55 recurring, 7 threat-specific), all static-reviewed with native execution pending. Native validation is pending; see [VALIDATION.md](VALIDATION.md).

## Check inventory

| Domain | ID prefix | Default | Opt-in | Manual-only | Total |
| --- | --- | ---: | ---: | ---: | ---: |
| [System Information](checks/system-information.md) | SYS | 3 | 0 | 4 | 7 |
| [Security Configuration](checks/security-configuration.md) | CFG | 2 | 0 | 5 | 7 |
| [Privilege Management](checks/privilege-management.md) | PRV | 0 | 0 | 9 | 9 |
| [Data Access Control](checks/data-access-control.md) | ACL | 1 | 1 | 7 | 9 |
| [Data Connectors and Integration](checks/data-connectors-and-integration.md) | INT | 1 | 0 | 8 | 9 |
| [Data Protection and Retention](checks/data-protection-and-retention.md) | DAT | 1 | 1 | 7 | 9 |
| [Logging and Auditing](checks/logging-and-auditing.md) | LOG | 0 | 0 | 9 | 9 |
| [Encryption and Key Management](checks/encryption-and-key-management.md) | ENC | 1 | 0 | 8 | 9 |
| [Analytics and Detection Rules](checks/analytics-and-detection-rules.md) | SVC | 0 | 1 | 8 | 9 |
| [Automation and Playbooks](checks/automation-and-playbooks.md) | APP | 0 | 1 | 8 | 9 |
| [Security Protection](checks/security-protection.md) | PRO | 0 | 0 | 9 | 9 |
| [Content and Supply Chain Integrity](checks/content-and-supply-chain-integrity.md) | SUP | 0 | 1 | 8 | 9 |
| **Total** | | **9** | **5** | **90** | **104** |

## Scope and prerequisites

- **Connection:** Existing local SDK context. **Workspace:** One independently approved tenant GUID, subscription GUID and full ARM resource ID of a Log Analytics workspace. The ARM resource ID is not the workspace/customer GUID. No workspace discovery, linked-resource traversal, tenant-wide or cross-workspace collection.
- Use a dedicated, trusted PowerShell 7 process with exactly one supported Az.Accounts module loaded and an existing authorized AzureCloud context. Confirm the account, tenant, subscription and workspace independently. No automatic login, context switching, consent, role activation, module installation, concurrent context changes or HTTP/debug tracing. The guard checks SDK context and returned resource identity, not independent token validity or workspace ownership.
- All remote checks require `Microsoft.OperationalInsights/workspaces/read` on the named workspace. Additional reads are listed below. Confirm actual RBAC, service support and licensing. Do not expand privileges merely to collect evidence. No log-query or data-plane permissions are required by the automated configuration collector.
- The full ARM configuration response may be retrieved in process even when only projected metadata is emitted. Opt-in inventory reads may include sensitive rule definitions, action conditions or table schemas; approve access to those responses separately. Never export raw responses. Use sanitized manual owner evidence instead when collection is not approved.
- Prefer the Defender portal for manual Sentinel configuration evidence and Azure resource views for Azure-native settings. Azure infrastructure and directory controls are covered by [Azure](../../Cloud/Azure/README.md) and [Entra ID](../../Identity/Microsoft-Entra-ID/README.md); Defender custom detections and operational queries are outside this configuration collector.

## Collection

Inspect scripts and replace illustrative values with independently approved scope values. Run from the repository root in an approved PowerShell 7 process.

```powershell
# Offline automated inventory; no Az.Accounts module or connection required
.\SIEM\Microsoft-Sentinel\collect-all.ps1 -List

$tenant = [guid]'00000000-0000-0000-0000-000000000001'
$subscription = [guid]'00000000-0000-0000-0000-000000000002'
$workspace = '/subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-soc/providers/Microsoft.OperationalInsights/workspaces/la-sentinel'
$scope = @{
    ExpectedTenantId = $tenant
    ExpectedSubscriptionId = $subscription
    ExpectedWorkspaceResourceId = $workspace
}

# Nine default checks
.\SIEM\Microsoft-Sentinel\collect-all.ps1 @scope

# Explicit opt-in; executes only the selected check
.\SIEM\Microsoft-Sentinel\collect-all.ps1 @scope -CheckId SENTINEL-SVC-001

# Individual domain script
.\SIEM\Microsoft-Sentinel\scripts\system-information.ps1 @scope
```

`-List` parses the nine automated domain scripts and shared guard without executing them. Collection validates the whole explicit selection before dispatch, deduplicates IDs and runs in inventory order. Unknown or manual-only IDs fail closed. Explicit IDs replace the default selection rather than extend it. Domains with no automated checks have documentation only. Domains with opt-in checks only require explicit selection.

### Additional permissions and opt-in inventory

| Check | ARM read action beyond workspace read | Mode |
| --- | --- | --- |
| SENTINEL-SYS-003 | `Microsoft.SecurityInsights/onboardingStates/read` | Default |
| SENTINEL-ACL-002 | None | Opt-in |
| SENTINEL-DAT-002 | `Microsoft.OperationalInsights/workspaces/tables/read` | Opt-in |
| SENTINEL-SVC-001 | `Microsoft.SecurityInsights/alertRules/read` | Opt-in |
| SENTINEL-APP-001 | `Microsoft.SecurityInsights/automationRules/read` | Opt-in |
| SENTINEL-SUP-001 | `Microsoft.SecurityInsights/contentPackages/read` | Opt-in |

`SENTINEL-SYS-001` reads local context metadata only. The remaining default checks require workspace read. The opt-in network-access check uses the workspace response; the other opt-ins list bounded configuration inventories. Pagination accepts only matching commercial ARM host, workspace path, pinned API version and supported continuation parameters. Fixed limits: 20 pages and 5,000 rows per inventory, no extra TSR retries. SDK retry and timeout behavior is caller-controlled. Unsupported continuation shapes or identity mismatches stop collection; changing inventories are not guaranteed consistent snapshots.

## Output and interpretation

The collector emits one structured PowerShell object per selected check with ID, title, mode, scope, UTC collection time, expected scope identifiers, status, evidence count, projected evidence and diagnostic. No raw API bodies or assessment output files are written automatically.

| Status | Meaning |
| --- | --- |
| `collected` | Selected metadata was returned; not a compliance conclusion. |
| `partial` | Empty visible evidence or null metadata; review applicability, access and completeness. |
| `error` | Collection or result validation failed; evidence not confirmed. |
| `not_run` | A previous check aborted; no request attempted for this check. |

The central collector preserves previously emitted rows, emits `error` and `not_run` statuses after a dispatch failure and terminates with an error. Initial scope, context, syntax or selection failures stop before dispatch. Direct domain scripts stop on errors; record remaining checks as not run. Do not interpret absence, nulls or unsupported features as proof of security. Do not enable HTTP/debug tracing to investigate errors containing sensitive definitions. Review protected local diagnostics and authorized owner evidence.

Use the [repository evidence handling guidance](../../README.md#evidence-handling-and-interpretation). Never commit assessment evidence. No operational KQL, log data, credentials, watchlist entries, playbook runs, linked-resource reads or configuration modifications are part of automation. See the separate [Operational Query Collection](queries/README.md) for Sentinel operational investigations and its own validation records; the configuration collector never invokes these queries.

## References

- [Azure context documentation](https://learn.microsoft.com/en-us/powershell/azure/context-persistence)
- [Sentinel roles and permissions](https://learn.microsoft.com/en-us/azure/sentinel/roles)
- [Validation status](VALIDATION.md)
