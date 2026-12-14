# AWS Security Review

Configuration evidence collection for authorized AWS commercial accounts. Uses AWS CLI v2 and Python 3.10+ (standard library only). Manual procedures cover controls that require wider scope, sensitive evidence or data-plane access. Native validation is pending; see [VALIDATION.md](VALIDATION.md).

## Check inventory

| Domain | ID prefix | Default | Opt-in | Manual-only | Total |
| --- | --- | ---: | ---: | ---: | ---: |
| [System Information](checks/system-information.md) | SYS | 3 | 0 | 4 | 7 |
| [Security Configuration](checks/security-configuration.md) | CFG | 2 | 0 | 5 | 7 |
| [Identity and Privilege Management](checks/privilege-management.md) | PRV | 0 | 4 | 6 | 10 |
| [Organizations and Governance](checks/organizations-and-governance.md) | GOV | 0 | 0 | 9 | 9 |
| [Network Security](checks/network-security.md) | NET | 0 | 4 | 5 | 9 |
| [Encryption and Key Management](checks/encryption-and-key-management.md) | ENC | 0 | 5 | 4 | 9 |
| [Data Protection and Storage](checks/data-protection-and-storage.md) | DAT | 0 | 2 | 7 | 9 |
| [Resource Access Control](checks/resource-access-control.md) | ACL | 0 | 2 | 7 | 9 |
| [Compute and Container Security](checks/compute-and-container-security.md) | SVC | 0 | 4 | 5 | 9 |
| [Applications and Workload Identities](checks/applications-and-workload-identities.md) | APP | 0 | 1 | 8 | 9 |
| [Supply Chain and Component Integrity](checks/supply-chain-and-component-integrity.md) | SUP | 0 | 2 | 7 | 9 |
| [Patch and Update Management](checks/patch-and-update-management.md) | PAT | 0 | 1 | 8 | 9 |
| [Logging and Auditing](checks/logging-and-auditing.md) | LOG | 0 | 1 | 8 | 9 |
| [Security Protection](checks/security-protection.md) | PRO | 0 | 1 | 8 | 9 |
| [Backup and Recovery](checks/backup-and-recovery.md) | BAK | 0 | 2 | 7 | 9 |
| [Integration and Trust Boundaries](checks/integration-and-trust-boundaries.md) | INT | 0 | 1 | 8 | 9 |
| **Total** | | **5** | **30** | **106** | **141** |

## Scope and prerequisites

- **Connection:** Existing non-root session principal; exact ARN, not just its underlying IAM role. **Account:** One independently approved 12-digit account ID. **Region:** One explicitly approved commercial region. Account-global IAM and Account Management APIs may use endpoints outside the selected region; this is not a geographic network isolation mechanism. **Organization, cross-account and data plane:** separately authorized manual reviews only. Do not follow references or automatically discover additional accounts/regions.
- Use a dedicated, trusted process, host, PATH, DNS and AWS CLI v2 installation. Establish temporary credentials independently and provide `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` and `AWS_SESSION_TOKEN` in the process environment. Never pass credential values as arguments or include them in evidence. The helper snapshots these values, isolates AWS configuration, disables metadata fallback and ignores inherited custom endpoints, proxies and CA overrides; direct standard AWS endpoint connectivity is required. Do not use debug tracing or change trusted files during execution. No automatic credential refresh, login, role assumption or scope expansion.
- Confirm per-check IAM read actions, visibility, service applicability and operational limits. `sts:GetCallerIdentity` requires no grant; identity verification does not establish MFA, effective authorization or completeness. No additional policy grants or data-plane privileges should be introduced merely to collect evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html) and [CLI environment variables](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html).
- Guest OS and database-engine security belong to their respective platforms; AWS-side configuration belongs here. SIEM-specific configuration and operational query collections are separate. See [Cloud overview](../README.md) and [design principles](../../docs/DESIGN_PRINCIPLES.md).

## Collection

Inspect the scripts first. Run from the repository root. Replace the illustrative account, region and exact session ARN with independently approved values.

```sh
# Offline automated inventory; no AWS CLI or credentials needed
python -B Cloud/AWS/collect-all.py --list

# Default checks
python -B Cloud/AWS/collect-all.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session"

# Explicit selection replaces the default set; opt-ins require approval
python -B Cloud/AWS/collect-all.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-NET-001 AWS-ENC-001 --max-pages 20
```

Individual domain scripts remain independently usable. The collector loads 15 fixed trusted local scripts and their `CHECKS` definitions (Organizations and Governance is manual-only), validates definitions and selection, and delegates to the existing shared runner. Default checks execute in inventory order; explicit selections execute in the supplied order. Unknown, manual-only and duplicate IDs are rejected before CLI execution. One `Session` and fixed credential snapshot are used for the entire invocation; STS rechecks account, exact ARN and UserId before and after reads. A failing check stops subsequent collection. `--list` imports trusted local definitions but performs no AWS requests. Python `-B` avoids writing bytecode caches.

The helper uses AWS CLI JSON output and explicit projections (client-side, not server-side redaction). The service can return more metadata internally than the projection emits; inspect the underlying API and do not enable debug output. Paginated checks use CLI opaque continuation tokens, a 100-item CLI batch size and a default maximum of 20 batches (`--max-pages` 1–100). Duplicate IDs, repeated tokens, unexpected response shapes and exhausted page budgets cause failure, not successful partial inventories. Some APIs have lower supported page sizes and remain manual-only. The subprocess timeout is 60 seconds per call (15 seconds for the version check), not a whole-run limit; no additional retries are configured by TSR. See [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html). Native CLI alternatives in the check files do not inherit the guard and must only be run in an independently verified isolated context. Normal requests, charges where applicable, audit logs, local temporary files and resource usage may occur.

### Evidence output

The collector emits JSON Lines to stdout with `CheckId`, `Title`, `Mode`, `Scope`, `AccountId`, `Region`, `CollectedAtUtc`, `Status`, and either `Data` or `Error`. No automatic report file is created. Capture output securely; local temporary empty configuration files are removed at the end of the run. Account-global records carry the invocation region for context, not a claim that the setting is regional.

| Status | Meaning |
| --- | --- |
| collected | Selected visible metadata returned and passed structural checks; not proof of completeness or compliance |
| access_denied | A recognized access-denied or unauthorized-operation error; evidence not confirmed |
| error | Collection or validation failure; evidence not confirmed |
| not run (assessment record) | Remaining selected IDs after a failure, or all IDs if initialization fails; no JSONL records are synthesized for them |

Exit code 0 indicates successful execution of the selected checks or listing; 1 indicates collection failure; 2 indicates argument/selection error. Initialization failures may only produce a sanitized stderr diagnostic. Prior successful JSONL records remain available. Missing fields, nulls, empty results, expired credentials and unavailable services need contextual interpretation. Do not infer a secure, insecure or compliant state from collection status alone.

## Suggested review order

Establish account ownership, approved regions and governance first. Review IAM roles, resource policies and effective access alongside Organizations evidence. Review network boundaries, key management and storage, then compute, workload identities, supply chain and patch evidence. Finish with logging, protection, backup and trust boundaries. Distinguish default configuration from actual resource state, role trust from permission grants, service activation from effective protection, and backup metadata from demonstrated recovery. Use existing owner evidence for runtime checks without initiating tests or changes. Record the repository revision, UTC, CLI/Python versions, approved account and region, selected IDs, permission and service limitations, and per-check status. Protect all output outside the repository; sanitize before sharing.
