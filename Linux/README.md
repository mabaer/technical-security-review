# Linux Security Review

**Status: Implemented for v0.1.0 preview.** Native Bash syntax, 11 offline orchestration regression tests and initial Debian container execution have been checked. Full host and cross-distribution validation remain pending; see [VALIDATION.md](VALIDATION.md).

A collection of independently usable commands and optional Bash scripts for authorized Linux configuration reviews. The focus is technical evidence, not compliance scoring, exploitation or automatic remediation. See the shared [design principles](../docs/DESIGN_PRINCIPLES.md).

## Applicability and prerequisites

- Intended for common Linux distributions (Debian, Ubuntu, RHEL, Rocky Linux, AlmaLinux and SUSE). Other Unix platforms are not included. Distribution and version compatibility are not guaranteed.
- Bash 4+ is the intended script baseline; Bash 5.2 is the tested version. Native utilities are used where available (e.g. awk, stat, uname, ip, ss, lsblk, systemctl). There is no Python, jq or additional agent requirement. Individual checks may require additional installed utilities; do not install them merely to complete collection without authorization.
- Execute from a trusted local checkout with a trusted shell environment and PATH. Inspect scripts, configuration paths, parent directories, symlink targets and mounts before running. Standard paths can be redirected or backed by remote or automounted storage; do not run checks whose targets or side effects are outside the authorized scope. Do not use environment overrides that redirect local management calls to remote services.
- Start with an authorized unprivileged shell. Some evidence is unavailable without additional permissions; no script invokes sudo or automatically elevates. If authorized, execute only the necessary checks from an appropriate privileged shell.
- Container and namespace visibility may differ from the host. Results refer to the current execution context, not necessarily an entire machine. No automatic host namespace entry or remote collection.
- No intended configuration changes, package refreshes, authentication attempts, service activation, recursive scans, external telemetry or report persistence. Normal read operations can still incur load, trigger logging, access mounted storage or affect local management state. Review these effects before use.

## Security domains

| Domain | Documentation | Optional script |
| --- | --- | --- |
| System Information | [SYS](checks/system-information.md) | [system-information.sh](scripts/system-information.sh) |
| Password Policy | [PWD](checks/password-policy.md) | [password-policy.sh](scripts/password-policy.sh) |
| Account Management | [ACC](checks/account-management.md) | [account-management.sh](scripts/account-management.sh) |
| Privilege Management | [PRV](checks/privilege-management.md) | [privilege-management.sh](scripts/privilege-management.sh) |
| Authentication & PAM | [AUTH](checks/authentication.md) | [authentication.sh](scripts/authentication.sh) |
| SSH Security | [SSH](checks/ssh-security.md) | [ssh-security.sh](scripts/ssh-security.sh) |
| Network Security | [NET](checks/network-security.md) | [network-security.sh](scripts/network-security.sh) |
| Logging & Auditing | [LOG](checks/logging-and-auditing.md) | [logging-and-auditing.sh](scripts/logging-and-auditing.sh) |
| Security Protection | [PRO](checks/security-protection.md) | [security-protection.sh](scripts/security-protection.sh) |
| Encryption | [ENC](checks/encryption.md) | [encryption.sh](scripts/encryption.sh) |
| Services & Features | [SVC](checks/services-and-features.md) | [services-and-features.sh](scripts/services-and-features.sh) |
| Patch Management | [PAT](checks/patch-management.md) | [patch-management.sh](scripts/patch-management.sh) |
| File System Security | [FS](checks/file-system-security.md) | [file-system-security.sh](scripts/file-system-security.sh) |
| General Security Configuration | [CFG](checks/security-configuration.md) | [security-configuration.sh](scripts/security-configuration.sh) |

## Usage

Commands below assume the repository root as the working directory. Review each relevant check and its notes before running it.

### Targeted review

Copy a standalone command from the domain documentation or invoke an individual check:

```bash
bash Linux/scripts/privilege-management.sh --check-id LIN-PRV-002
```

Run all default checks in a domain, or list available automated checks without collecting evidence:

```bash
bash Linux/scripts/network-security.sh
bash Linux/scripts/network-security.sh --list-checks
```

Domain scripts support repeated `--check-id` arguments, `--list-checks` and `--help`. Duplicate selections run once. Manual-only procedures are never executable through these interfaces.

### Platform collector

[collect-all.sh](collect-all.sh) discovers and invokes the existing domain scripts. It does not duplicate check implementations or require a separate check registry. It resolves the scripts directory relative to its own location, not the current working directory.

Discover modules and automated checks (offline):

```bash
bash Linux/collect-all.sh --list-modules
bash Linux/collect-all.sh --list-checks
```

Run all default checks in available modules:

```bash
bash Linux/collect-all.sh
```

Run default checks only in selected modules (names are script filenames without `.sh`):

```bash
bash Linux/collect-all.sh --module password-policy --module ssh-security
```

Run only explicitly selected check IDs across domains:

```bash
bash Linux/collect-all.sh \
    --check-id LIN-PWD-001 \
    --check-id LIN-SSH-002
```

Explicitly opt in to a more sensitive or broader check:

```bash
bash Linux/collect-all.sh --check-id LIN-PRV-004
```

`--module` and `--check-id` cannot be combined. There is intentionally no bulk opt-in flag. The platform collector validates the inventory and requested selection before collecting evidence, deduplicates selections, and executes each selected check once in deterministic module filename and native check order, not argument order. Unknown or manual-only IDs are rejected. An ordinary failure does not stop subsequent checks; interruption can leave an incomplete collection.

**Discovery trust boundary:** All regular non-symlink `.sh` files directly inside `Linux/scripts/` are considered domain scripts. Discovery executes each script with `--list-checks`, even for targeted collection; this interface must remain evidence-free. This is not a sandbox. Keep only reviewed domain scripts in that directory. Missing modules are not reconstructed or automatically downloaded; compare the list of available modules with the domain table before a full review. Duplicate IDs, malformed inventory rows, symlinked scripts or an empty script directory fail preflight.

### Execution modes

| Mode | Behavior |
| --- | --- |
| Default | Included in the relevant default collection. Review scope and prerequisites first. |
| Opt-in | Automated only when its specific check ID is explicitly selected. |
| Manual only | Documentation only; run the applicable procedure separately after confirming scope. |

Opt-in checks may expose sensitive configuration, connection metadata or wider inventory. Manual checks may need additional privileges or have additional side effects; follow their individual notes. Do not interpret automatic collection as authorization for manual procedures.

## Output and evidence handling

Domain discovery emits tab-separated `CheckId`, `Title`, `Mode` fields. Platform discovery appends `Module` as a fourth field. Collection streams native text evidence, framed by check ID and timestamps, to stdout. Diagnostics and collector progress go to stderr. Example (synthetic):

```text
=== LIN-PWD-001 | Password Aging Defaults ===
CollectedAtUtc: 2026-12-09T12:00:00Z
Evidence:
Source: /etc/login.defs
160: PASS_MAX_DAYS 90
CollectionStatus: collected
=== END LIN-PWD-001 ===
```

| Collection status | Meaning |
| --- | --- |
| `collected` | The command completed with evidence according to its collection contract; not a security pass. |
| `partial` | Incomplete or partially parsed evidence. |
| `not_supported` | Required tool, interface or applicable configuration was unavailable or not visible. |
| `access_denied` | A permission restriction was explicitly recognized. Some utilities may instead return a generic error. |
| `not_applicable` | Check explicitly determined it was not applicable. |
| `error` | Other collection failure. |

Unselected checks have no result block. The central collector streams evidence and verifies the expected result envelope and child exit code together; missing, truncated, duplicate or inconsistent blocks count as incomplete. An unexpected child failure may still leave partial output; inspect diagnostics and compare expected IDs with complete result blocks. This is human-readable text, not JSON or a robust machine-parsing protocol; configuration values can contain unusual text. No automatic security verdicts are produced.

| Exit code | Meaning |
| --- | --- |
| 0 | All selected checks completed or were explicitly not applicable; also successful discovery/help. |
| 1 | At least one check was incomplete, unsupported, denied or failed. Review evidence and diagnostics; later checks are still attempted. |
| 2 | Invalid invocation, unsupported execution platform or collector discovery/preflight failure. |
| 130 / 143 | Collector interrupted or terminated (where handled); output may be incomplete. |

If authorized to persist evidence, use a protected directory outside the repository. For example, from a private shell and a pre-created private evidence directory:

```bash
umask 077
bash Linux/collect-all.sh > /path/to/private/evidence/linux.txt \
    2> /path/to/private/evidence/linux-diagnostics.txt
rc=$?
printf 'Collector exit: %s\n' "$rc"
```

Replace paths with approved local destinations; avoid overwriting existing evidence. The collector does not create report files on its own. Protect both evidence and diagnostics: they may include account names, network details, policy settings, installed package versions or sensitive paths. Sanitize before sharing; never commit assessment output. Store the repository revision, collection time, host/namespace context and execution identity with evidence. Read the shared [security policy](../SECURITY.md).

## Interpretation and limitations

- Configured settings, runtime state and effective policies are distinct. Included files, overrides, distribution defaults, PAM/SSH control flow and centrally managed policies can change effective settings.
- Local account inventories do not enumerate LDAP/AD identities. Configured NSS sources are not evidence of directory availability.
- Local service state is not proof of health, enforcement or telemetry delivery. Review end-to-end event delivery separately.
- Mount flags are limited to selected exact mountpoint entries. Encrypted device mappings do not establish encryption coverage for all data. No key material is collected intentionally.
- Package inventory is not a vulnerability assessment. Automated package enumeration currently focuses on dpkg; RPM and current vendor security advisory checks remain manual. No package cache refresh is performed by default.
- Missing files, empty results and unsupported interfaces are not proof that a control is absent. Some checks are deliberately limited lexical inventories rather than complete configuration parsers.

## Maintenance

Add a stable ID and concise check documentation first, using the [check template](../docs/CHECK_TEMPLATE.md). Automation is optional. For an automated check, update its domain script's implementation and native discovery metadata; the full collector discovers it automatically. New domain scripts must implement the existing interface, emit exactly three tab-separated inventory fields per check, keep discovery offline, preserve collection statuses and return the documented exit codes. Add the domain to this table and update validation notes when appropriate. Keep IDs unique across the platform. No generator or duplicated full-collector implementation is required.

See [VALIDATION.md](VALIDATION.md) for tested environments and outstanding compatibility work.

## Regression tests

Run the [offline harness](test-collector.py) from the repository root: `python3 Linux/test-collector.py`. Offline synthetic tests passed; native target testing is still required. See [VALIDATION.md](VALIDATION.md) for the recorded scope and limitations.
