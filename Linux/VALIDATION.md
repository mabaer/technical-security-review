# Linux Validation

**Status: Draft.** Native Bash syntax validation and limited execution tests have passed in a Debian container. This is a living validation record and plan, not a certification or claim of cross-distribution compatibility.

## Consolidation baseline

Tested 9 December 2026 using the six Linux module archives and the latest available repository export (which predates the Linux commits). Tests used a Debian GNU/Linux 13 (trixie) container, Bash 5.2.37, Linux 6.18.64, x86_64 Bash build, execution UID 0 inside the container. Container root is not equivalent to unrestricted host root. The final merged repository and its commit ID have not been independently obtained. Record the actual repository revision when repeating validation.

| Validation | Result |
| --- | --- |
| Domain file inventory | 14 Markdown check files and 14 domain scripts |
| Documented check IDs | 130 unique |
| Automated check IDs and titles | 79, matching documentation and discovery |
| Modes | 66 default, 13 opt-in, 51 manual-only; consistent with documentation |
| Bash syntax (`bash -n`) | All 15 scripts, including collector, passed |
| Discovery and selection | Passed: module discovery, check discovery, multiple selections, deduplication, working directory independence |
| Invocation rejection | Passed: missing values, invalid names, unknown/manual-only IDs, mixed selection types, invalid help combinations; no collection on rejection |
| Synthetic collector fixtures | Passed: empty directory, duplicate IDs, malformed inventory, symlink rejection, continuation after unexpected child exit; checkout path containing spaces |
| Default collection | All 66 selected checks emitted complete result blocks; no opt-in checks executed |
| Explicit opt-in collection | All 13 selected checks emitted complete result blocks; no default checks executed |
| Manual procedures | Not executed in consolidation |

The `system-information.sh` and `password-policy.sh` CLI wrappers were aligned with the later modules' empty-array handling (`selected_count` and guarded array iteration). The check functions, IDs, modes and documentation were not changed. Older Bash 4 releases still require direct testing.

### Observed collection results

These are collection statuses, not security findings. Unsupported checks and partial results are expected in a minimal container; they do not represent successful evidence retrieval.

| Collection | Selected | Collected | Partial | Not supported | Access denied / error | Exit |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Default | 66 | 43 | 2 | 21 | 0 | 1 |
| Explicit opt-in | 13 | 7 | 0 | 6 | 0 | 1 |
| Total | 79 | 50 | 2 | 27 | 0 | — |

The container lacks a full systemd host context, an installed OpenSSH server, auditd tooling and several security/crypto interfaces. No actual LUKS header, remote identity provider, firewall ruleset, log contents or private key was inspected. Earlier module-level parser fixture tests provide limited additional evidence; the consolidation does not establish a comprehensive security review of every parser. Native shell linting beyond `bash -n` was not performed. No external update checks were initiated.

## Reproduction

Run in an authorized disposable Linux lab using reviewed scripts, a trusted environment and approved local paths. Commands assume the repository root. Syntax and discovery do not collect target evidence.

```bash
for script in Linux/collect-all.sh Linux/scripts/*.sh; do
    bash -n "$script" || exit 1
done
bash Linux/collect-all.sh --list-modules
bash Linux/collect-all.sh --list-checks
```

At this baseline, the list should have 14 modules and 79 automated check rows. Review inventory differences when adding checks. The following targeted examples should run only the selected evidence checks:

```bash
bash Linux/collect-all.sh --check-id LIN-SYS-002
bash Linux/collect-all.sh --module system-information --module account-management
bash Linux/collect-all.sh --check-id LIN-SYS-002 --check-id LIN-SYS-002
```

The following should reject the request with exit 2 before collecting evidence:

```bash
bash Linux/collect-all.sh --check-id LIN-SYS-007
bash Linux/collect-all.sh --module unknown-module
bash Linux/collect-all.sh --module system-information --check-id LIN-SYS-002
```

After confirming scope for every default check, run `bash Linux/collect-all.sh`; compare complete check blocks with the default inventory, review stderr and record its exit code. Select authorized opt-in IDs individually. Do not treat exit 1 as a compliance failure. Check that unavailable dependencies, unreadable files and unexpected utility failures are represented accurately and do not silently become successful checks. Test malformed discovery and child failures only with synthetic copies of scripts in an isolated checkout. No production configuration changes are required for these tests.

## Outstanding validation matrix

| Environment | Focus | Status |
| --- | --- | --- |
| Debian 13 container, Bash 5.2, container UID 0 | Initial default/opt-in collection and interface tests | Limited tests completed |
| Debian / Ubuntu systemd VM | Services, PAM, SSH, audit, journald, AppArmor, APT | Pending |
| RHEL / Rocky / AlmaLinux VM | SELinux, authselect, crypto policies, FIPS indicators, RPM manual checks | Pending |
| SUSE VM | AppArmor, systemd, zypper and RPM differences | Pending |
| Older supported Bash 4 release and older utilities | Array handling, CLI flags and missing options | Pending |
| Unprivileged vs authorized privileged sessions | Permissions, access-denied and partial evidence | Pending |
| Host vs container, separate namespaces | Network, mounts, LSM and kernel visibility | Pending |
| Authorized isolated identity integration lab | NSS/PAM/SSH/sudo boundaries; manual procedures only where scoped | Pending |
| LUKS-enabled VM, Secure Boot and TPM where available | Storage and platform trust evidence, no key extraction | Pending |
| Logging/endpoint protection lab | Configured versus active state, local retention and verified delivery separately | Pending |

For each test, record date, repository revision, distribution/version, kernel, Bash and utility versions, namespace, privilege context, selected IDs, expected and actual collection statuses, defects and limitations. Use synthetic fixtures for unusual or sensitive configuration values. Compare evidence with independently inspected known settings; do not weaken security controls merely to produce test cases. Keep test evidence private.

## Known limitations and review priorities

- Scope is based on reviewed standard paths and native tools, not a filesystem sandbox or remote-access prohibition enforced by the kernel. Symlinked parent paths, automounts, inherited environment settings and local management endpoints need review before collection.
- Configuration parsers are selective; they cannot establish every effective rule, override or unsupported syntax. Malformed or nonstandard inputs need further negative testing. Missing evidence is not a control absence finding.
- The first validation used a privileged container identity; permission-restricted behavior and complete daemon-backed interfaces are not fully tested. Some utilities classify permission failures as generic errors.
- Native output is streamed without a collector-owned timeout or structured serialization. A blocked local operation may delay subsequent checks; use an authorized lab and interrupt if necessary. After interruption or abnormal exit, check for missing result blocks.
- RPM collection and current patch availability remain manual. Confirm distro-specific utility behavior and external communication boundaries before using those procedures.
- Manual checks remain documentation-only; selected file and device paths, privacy restrictions, privilege requirements and side effects must be evaluated separately.

Broader runtime validation is required before representing Linux as tested across supported distributions. Update this document as evidence becomes available.

## QA-FIX-01 — result completeness (2026-12-14)

Addresses QA01-001. The central collector streams the native line-oriented text envelope to stdout while validating its expected ID/title, timestamp format, evidence header, exactly one allowed collection status and matching end marker. Child exit code and envelope status must agree (0 for collected/not_applicable, 1 otherwise). Missing, duplicate, malformed and truncated blocks are incomplete even if the child exits 0. Existing stderr and text evidence remain visible, including malformed output; consumers must inspect the collector exit code and diagnostics. No whole-result buffer or temporary evidence file is used. The envelope is a text protocol, not a binary transport; marker-like lines beginning with `=== LIN-`, `=== END LIN-` or `CollectionStatus:` are reserved, so ambiguous framing fails closed. This checks framing, not semantic evidence correctness.

Executed against the supplied archive with the patch: `bash -n` on all 15 shell scripts; offline inventory (79 IDs, 66 default and 13 opt-in); `python3 Linux/test-collector.py` (11 tests passed, including multiple malformed envelope/exit-status cases); limited native `LIN-SYS-002` smoke test passed. The Python 3 standard-library harness is a development/test dependency only; the collector remains Bash-only. Synthetic cases include valid empty evidence, preserved text/stderr, missing/duplicate/truncated results, status/exit mismatch, interruption exit codes, continuation, and opt-in selection. Full native host collection and Bash 4 compatibility remain pending for this correction; earlier baseline results are not retests.
