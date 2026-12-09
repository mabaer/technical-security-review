# Privilege Management

Draft. Target: common Linux distributions; Bash 4+ for the optional script. Automated checks inspect standard local files only, do not invoke sudo, and do not resolve policy includes or directory-service identities. Policy metadata and group memberships are sensitive. Read-only refers to intended configuration effects, not a guarantee of no logging or filesystem access effects.

## LIN-PRV-001 — Sudoers Policy Source Configuration

Retrieve the explicitly configured sudoers source entry in /etc/nsswitch.conf.

```bash
awk '/^[[:space:]]*sudoers[[:space:]]*:/ {sub(/#.*/, ""); print}' /etc/nsswitch.conf
```

**Notes:** Missing entries may use defaults. Custom policy plugins or paths may differ. No NSS lookups are performed.

**References:** [sudoers(5)](https://man7.org/linux/man-pages/man5/sudoers.5.html)

## LIN-PRV-002 — Sudoers File & Drop-in Metadata

Retrieve numeric ownership, modes and file types for /etc/sudoers, the standard drop-in directory and candidate files.

```bash
bash Linux/scripts/privilege-management.sh --check-id LIN-PRV-002
```

**Notes:** Run from the repository root. Does not follow symlink entries or enumerate arbitrary include paths. Candidate names containing dots or ending in ~ are excluded, as in standard sudoers includedir processing. Candidate presence is not proof of inclusion. Directory enumeration may require elevated privileges; partial results are possible.

**References:** [sudoers(5)](https://man7.org/linux/man-pages/man5/sudoers.5.html)

## LIN-PRV-003 — Security-Relevant Local Group Memberships

Retrieve listed and primary memberships of selected local groups: GID 0, sudo, wheel, admin, docker, lxd, disk and libvirt.

```bash
bash Linux/scripts/privilege-management.sh --check-id LIN-PRV-003
```

**Notes:** Run from the repository root. These are review candidates, not a definitive list of privileged groups. Their permissions depend on local policy and installed software. No directory-service or nested group expansion; actual sudo access is not inferred.

**References:** [group(5)](https://man7.org/linux/man-pages/man5/group.5.html), [sudoers(5)](https://man7.org/linux/man-pages/man5/sudoers.5.html)

## LIN-PRV-004 — Sudoers Policy Indicators

Identify source locations of selected textual policy indicators (include directives, Defaults, NOPASSWD and SETENV) without returning entire rule text or command arguments.

```bash
bash Linux/scripts/privilege-management.sh --check-id LIN-PRV-004
```

**Notes:** Opt-in. Run from the repository root with an already authorized identity that can read the policy files. Inspects the standard main file and visible candidate drop-ins only; skips symlink entries. This is a lexical review aid, not a sudoers parser: aliases, continuations, escaping, comments, overrides and custom sources can lead to missing or misleading indicators. Includes are not followed. No output does not establish absence of a privilege or option.

**References:** [sudoers(5)](https://man7.org/linux/man-pages/man5/sudoers.5.html)

## LIN-PRV-005 — Sudoers Configuration Validation

Validate syntax and applicable included files with the native sudoers checker.

```bash
visudo -c
```

**Notes:** Manual only. Run using an already authorized privileged shell if needed. Confirm configured policy paths and includes are within scope before execution; the native checker may follow includes, and diagnostics may contain sensitive policy text. Use check mode only, not the editor. Successful parsing does not establish secure privilege assignments or evaluate remote policy sources.

**References:** [visudo(8)](https://man7.org/linux/man-pages/man8/visudo.8.html)

## LIN-PRV-006 — Detailed Sudoers Rules & Defaults

Inspect one authorized local policy file, including rules, aliases, command restrictions, run-as settings and Defaults.

```bash
sed -n '1,200p' /etc/sudoers
```

**Notes:** Manual only. Select each applicable local include file explicitly and inspect further line ranges if required. Requires read access, commonly root. Review NOPASSWD/PASSWD, SETENV/NOSETENV, authentication, environment handling, logging and command restrictions in context. Raw policy may contain secrets or sensitive command arguments; redact before exporting. Do not execute or source the policy file.

**References:** [sudoers(5)](https://man7.org/linux/man-pages/man5/sudoers.5.html)

## LIN-PRV-007 — Effective Sudo Privileges for a Selected User

List privileges for an explicitly selected authorized identity on the current host without running a delegated command.

```bash
sudo -n -l -U exampleuser
```

**Notes:** Manual only. Requires authorization to list another user's privileges. On supported versions, add -N to suppress credential timestamp updates. May contact external policy/identity sources, generate audit records or update authentication state; confirm scope first. -n avoids prompting but does not guarantee success. Do not execute a listed command or retry authentication automatically. Output may include sensitive arguments.

**References:** [sudo(8)](https://man7.org/linux/man-pages/man8/sudo.8.html)

## LIN-PRV-008 — SUID & SGID Files in a Selected Directory

Inventory set-user-ID and set-group-ID bits on regular files within an explicitly selected local directory.

```bash
find -P /usr/bin -xdev -maxdepth 1 -type f \( -perm -4000 -o -perm -2000 \) -printf '%m %U:%G %p\n'
```

**Notes:** Manual only. Replace the directory with a verified local target. GNU find; no symlink following, limited depth, no full-system scan. The starting path must be checked for symlink or remote/automounted components. Mount options, user namespaces and file execution semantics influence effective privileges. Does not execute files or establish exploitability.

**References:** [find(1)](https://man7.org/linux/man-pages/man1/find.1.html)

## LIN-PRV-009 — Linux File Capabilities

Retrieve capability metadata for one explicitly selected local executable.

```bash
getcap /usr/bin/example
```

**Notes:** Manual only. Replace with an authorized, verified local executable. Requires the libcap utility. No recursive scan; no modification or execution of the target. File capabilities alone do not establish effective process privileges.

**References:** [getcap(8)](https://man7.org/linux/man-pages/man8/getcap.8.html), [capabilities(7)](https://man7.org/linux/man-pages/man7/capabilities.7.html)
