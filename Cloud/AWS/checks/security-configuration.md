# Security Configuration

[Domain script](../scripts/security-configuration.py) | [Shared scope guard](../scripts/_common.py)

**Scope and prerequisites:** AWS commercial partition (`aws`), Python 3.10+ and AWS CLI v2 for automated checks. Run from a trusted local process using independently approved account ID, region and exact non-root session principal ARN. The caller must establish temporary credentials outside TSR and expose them to the process as `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`; never paste credentials into commands, reports or chat. No profile loading, credential process, automatic login, refresh, role assumption, account or region switching. The helper uses a fixed in-memory credential snapshot and temporary empty configuration files, ignores inherited AWS configuration and custom endpoints, and uses the CLI's standard AWS endpoint resolution with certificate verification. IAM and Account Management are account-global; their standard endpoints may be outside the selected region. The region is explicit for regional requests, not a guarantee of geographic isolation. Direct AWS connectivity is required (custom proxies/CA overrides are not inherited). Verify trusted CLI installation, host, PATH and DNS; no debug/HTTP tracing. STS verifies account, partition and exact principal before and after reads; identity is not proof of permission, MFA or complete scope visibility. Use least privilege for each documented API action; `sts:GetCallerIdentity` requires no grant. No data-plane access or follow-up into referenced accounts. List commands use CLI JSON pagination with 100 items per batch, default maximum 20 batches (`--max-pages` 1–100), repeated-token and duplicate checks, and 60-second timeout per invocation; no extra retries. A failed or truncated inventory is not emitted as successful evidence. Empty results, missing fields, denied permissions and unsupported features are not evidence of security. Default execution selects only default checks; explicit `--check-id` selects approved automated checks. Stop on errors and mark remaining checks not run. Normal service requests, resource use and logging may occur. Evidence may contain identifiers and architecture; record UTC, revision, approved scope, collection status and limitations, and protect output outside the repository. Manual checks use existing sanitized owner evidence or explicitly authorized read-only console views; separate approval is required for organization-level or cross-account evidence. No changes, active tests, credential downloads, arbitrary payloads, or publication of evidence. See [STS identity](https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html), [CLI environment](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-envvars.html) and [CLI pagination](https://docs.aws.amazon.com/cli/latest/userguide/cli-usage-pagination.html).

Native CLI examples are alternatives for individually reviewed commands in an independently verified, isolated caller session, using the same account, principal and region as the guarded script. They do not inherit the Python guard. For paginated examples inspect the continuation token, continue only within approved limits using `--starting-token`, and omit tokens from evidence. A single batch is not a complete inventory if continuation is present.

Default collection: `python Cloud/AWS/scripts/security-configuration.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session"` (replace example values).

## AWS-CFG-001 — Root Credential and MFA Metadata

Collect root credential presence and MFA flags without using root credentials.

```text
python Cloud/AWS/scripts/security-configuration.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-CFG-001
```

Native CLI alternative (see prerequisites above):

```text
aws iam get-account-summary --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query 'SummaryMap.{AccountMFAEnabled:AccountMFAEnabled,AccountAccessKeysPresent:AccountAccessKeysPresent,AccountPasswordPresent:AccountPasswordPresent,AccountSigningCertificatesPresent:AccountSigningCertificatesPresent}'
```

**Notes:** Account scope. Evaluate together with centralized root access evidence. MFA absent is not automatically a weakness when member-account root credentials were deliberately removed. Flags do not identify actual authentication strength or recent root use. **Permissions:** iam:GetAccountSummary. Confirm feature and scope applicability.

**References:** [AWS documentation — get-account-summary](https://docs.aws.amazon.com/cli/latest/reference/iam/get-account-summary.html), [AWS documentation — id_root-enable-root-access](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_root-enable-root-access.html)

## AWS-CFG-002 — IAM Account Password Policy

Review the custom IAM user password policy.

```text
python Cloud/AWS/scripts/security-configuration.py --expected-account-id 123456789012 --region eu-central-1 --expected-principal-arn "arn:aws:sts::123456789012:assumed-role/ReviewRole/review-session" --check-id AWS-CFG-002
```

Native CLI alternative (see prerequisites above):

```text
aws iam get-account-password-policy --no-paginate --region eu-central-1 --output json --no-cli-pager --no-cli-auto-prompt --query 'PasswordPolicy.{MinimumPasswordLength:MinimumPasswordLength,RequireSymbols:RequireSymbols,RequireNumbers:RequireNumbers,RequireUppercaseCharacters:RequireUppercaseCharacters,RequireLowercaseCharacters:RequireLowercaseCharacters,AllowUsersToChangePassword:AllowUsersToChangePassword,ExpirePasswords:ExpirePasswords,MaxPasswordAge:MaxPasswordAge,PasswordReusePrevention:PasswordReusePrevention,HardExpiry:HardExpiry}'
```

**Notes:** Account scope. IAM users only; does not apply to root or federated identities. Optional fields may be null. NoSuchEntity must be reviewed against AWS default password behavior; it is not a successful collection or absence of all password requirements. **Permissions:** iam:GetAccountPasswordPolicy. Confirm feature and scope applicability.

**References:** [AWS documentation — get-account-password-policy](https://docs.aws.amazon.com/cli/latest/reference/iam/get-account-password-policy.html), [AWS documentation — id_credentials_passwords_account-policy](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_credentials_passwords_account-policy.html)

## AWS-CFG-003 — Root Credential Custody and Recovery

Review governance of any remaining root credentials and recovery channels.

```text
Use owner evidence to assess whether root sign-in is required, credential custody, independent recovery channels, hardware or phishing-resistant MFA where applicable, and emergency access approval. Correlate with AWS-CFG-001 and centralized root access evidence.
```

**Notes:** Manual-only. Account scope. Never request root passwords, recovery codes, MFA secrets or actual contact details. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — root-user-best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/root-user-best-practices.html)

## AWS-CFG-004 — Account Security Contact Governance

Review accountability for security notifications and contact maintenance.

```text
In the authorized account settings or sanitized owner record, confirm that a security alternate contact is maintained, monitored and reviewed. Record role ownership and review date only. Do not edit contact settings.
```

**Notes:** Manual-only. Account scope. Avoid personal email addresses and telephone numbers in evidence. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — manage-acct-update-contact-alternate](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-update-contact-alternate.html)

## AWS-CFG-005 — Temporary Credential and Session Policy

Review how human and machine sessions receive temporary credentials.

```text
Review existing federation and session policy evidence for credential lifetime, MFA enforcement, source identity attribution, session policy restrictions and exceptions for long-lived credentials. Correlate with AWS-PRV-002 and AWS-PRV-008.
```

**Notes:** Manual-only. Account scope. Do not retrieve credential material or perform sign-in tests. Role maximum duration and actual session duration differ. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

## AWS-CFG-006 — Regional STS Endpoint and Token Governance

Review regional endpoint use and token compatibility.

```text
Review approved architecture and client configuration evidence for regional STS use, legacy global endpoint dependencies, token compatibility and resilience requirements. Do not request tokens or change STS settings.
```

**Notes:** Manual-only. Account scope. The collection uses the CLI regional STS endpoint; this does not establish how other clients are configured. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — id_credentials_temp_enable-regions](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_credentials_temp_enable-regions.html)

## AWS-CFG-007 — Account Security Baseline and Exceptions

Review the approved account-level baseline and change process.

```text
Inspect the owner-maintained security baseline and approved deviations for account configuration, regions, identity and logging. Record review ownership, approval and expiry of exceptions; compare with collected evidence without deploying or changing controls.
```

**Notes:** Manual-only. Account scope. A documented baseline does not establish implementation or compliance. **Permissions:** Existing sanitized owner evidence or read-only access to the named configuration; no privilege expansion.. Confirm feature and scope applicability.

**References:** [AWS documentation — best-practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html), [AWS documentation — welcome](https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/welcome.html)
