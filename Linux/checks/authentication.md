# Authentication & PAM

Draft. Target: common Linux distributions; Bash 4+ for the optional script. Automated checks inspect standard local configuration paths only, do not execute PAM modules or perform NSS identity lookups. Run script invocations from the repository root. Configuration is not proof of enforcement; vendor configuration, generated profiles, includes and alternate paths require separate review. Treat identity and policy metadata as sensitive.

## LIN-AUTH-001 — NSS Identity Source Configuration

Retrieve explicit sources for account, group, shadow, initgroups and netgroup resolution.

```bash
awk '/^[[:space:]]*(passwd|group|shadow|initgroups|netgroup)[[:space:]]*:/ {sub(/#.*/, ""); print}' /etc/nsswitch.conf
```

**Notes:** Only source configuration is read, not account databases or password hashes. Missing entries may use defaults; source order and action clauses matter.

**References:** [nsswitch.conf(5)](https://man7.org/linux/man-pages/man5/nsswitch.conf.5.html)

## LIN-AUTH-002 — PAM Configuration File Inventory

Retrieve file types, numeric ownership and permissions of standard PAM configuration files and visible entries.

```bash
bash Linux/scripts/authentication.sh --check-id LIN-AUTH-002
```

**Notes:** Covers /etc/pam.conf and /etc/pam.d; symlink entries are not dereferenced. Vendor directories and custom application policy locations are not enumerated. Presence does not establish use by a service.

**References:** [pam.conf(5)](https://man7.org/linux/man-pages/man5/pam.conf.5.html)

## LIN-AUTH-003 — PAM Module & Control Flow Inventory

Retrieve selected PAM service types, control flag categories and module basenames in visible file order, with include indicators.

```bash
bash Linux/scripts/authentication.sh --check-id LIN-AUTH-003
```

**Notes:** Opt-in. Lexical inventory of regular files in /etc/pam.d only. No module arguments, extended control expressions or include targets are returned. Includes and symlinks are not followed; continuations and unsupported entries may produce partial evidence. In particular, authselect-managed symlink files need manual review. This is not a PAM interpreter and cannot establish effective policy. Compare password-related module arguments with [Password Policy](password-policy.md).

**References:** [Linux-PAM configuration syntax](https://man7.org/linux/man-pages/man5/pam.conf.5.html)

## LIN-AUTH-004 — Authentication Restriction File Metadata

Retrieve file type, mode and numeric ownership of visible standard access, time, securetty and nologin configuration paths.

```bash
bash Linux/scripts/authentication.sh --check-id LIN-AUTH-004
```

**Notes:** Does not inspect rule contents or enumerate access.d. The presence of a file does not establish that a PAM service uses it. Missing files are not proof that restrictions are absent.

**References:** [pam_access(8)](https://man7.org/linux/man-pages/man8/pam_access.8.html), [pam_nologin(8)](https://man7.org/linux/man-pages/man8/pam_nologin.8.html)

## LIN-AUTH-005 — Authselect Profile & Configuration

Review the active profile and configuration consistency on systems using authselect.

```bash
authselect current
authselect check
```

**Notes:** Manual only. Requires authselect, common on RHEL-family systems. Use these inspection commands only; do not select, apply or repair profiles. A valid generated configuration is not proof of secure authentication.

**References:** [authselect documentation](https://github.com/authselect/authselect)

## LIN-AUTH-006 — Selected PAM Service Configuration

Inspect the configuration for a selected service and explicitly review each relevant local include, in order.

```bash
sed -n '1,200p' /etc/pam.d/sshd
```

**Notes:** Manual only. Choose an authorized local file, verify symlink targets and continue beyond 200 lines if needed. Review auth/account/password/session stacks, control expressions, include/substack, ordering, module options and application-specific behavior. Do not source the file or execute modules. Redact sensitive arguments before retaining evidence. Account for vendor policy directories and /etc/pam.conf where applicable.

**References:** [pam.conf(5)](https://man7.org/linux/man-pages/man5/pam.conf.5.html)

## LIN-AUTH-007 — Central Identity Integration Service Status

Inspect local systemd service state for commonly used directory identity components.

```bash
systemctl show sssd.service winbind.service nslcd.service \
    --property=Id,LoadState,ActiveState,SubState,UnitFileState
```

**Notes:** Manual only. Requires systemd and an accessible local service manager; not all distributions use these unit names. May generate local management/audit events. Do not start services or request directory identities. A service state does not establish directory connectivity or policy enforcement; do not dump configuration files containing bind credentials.

**References:** [systemctl(1)](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)

## LIN-AUTH-008 — PAM Access Restriction Configuration

Inspect selected local access rules and their applicable service configuration.

```bash
sed -n '1,200p' /etc/security/access.conf
```

**Notes:** Manual only. Review applicable access.d files individually where supported, and alternative accessfile paths specified in pam_access arguments. Verify each target is local; inspect remaining lines if required. Rule order, user/group resolution and origins affect access decisions. Consider pam_time and pam_nologin separately. Raw rules can disclose internal identities and networks.

**References:** [access.conf(5)](https://man7.org/linux/man-pages/man5/access.conf.5.html), [pam_access(8)](https://man7.org/linux/man-pages/man8/pam_access.8.html)
