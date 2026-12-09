# Account Management

Draft. Target: common Linux distributions; Bash 4+ for the optional script. Local file-backed accounts and groups only. Account names, IDs, paths and memberships are sensitive assessment evidence. No password fields, hashes or shadow-file contents are collected by the script.

## LIN-ACC-001 — Local User Accounts

Retrieve local account names, numeric IDs, home directories and configured shells.

```bash
awk -F: 'NF==7 && $3~/^[0-9]+$/ && $4~/^[0-9]+$/ {print $1,$3,$4,$6,$7}' /etc/passwd
```

**Notes:** Does not enumerate directory-service accounts or establish whether a user can authenticate. Skips nonstandard records such as NIS compatibility directives.

**References:** [passwd(5)](https://man7.org/linux/man-pages/man5/passwd.5.html)

## LIN-ACC-002 — Local Group Inventory

Retrieve local group names, numeric IDs and explicitly listed members.

```bash
awk -F: 'NF==4 && $3~/^[0-9]+$/ {print $1,$3,$4}' /etc/group
```

**Notes:** The member field does not necessarily include accounts whose primary GID is the group. No external group expansion.

**References:** [group(5)](https://man7.org/linux/man-pages/man5/group.5.html)

## LIN-ACC-003 — Accounts with UID 0

Identify locally defined accounts with numeric UID 0.

```bash
awk -F: 'NF==7 && $3~/^[0-9]+$/ && $3+0==0 {print $1,$3,$4,$7}' /etc/passwd
```

**Notes:** UID 0 has special meaning within the applicable user namespace. This does not enumerate every privileged identity or establish host-root privileges in containers.

**References:** [passwd(5)](https://man7.org/linux/man-pages/man5/passwd.5.html)

## LIN-ACC-004 — Configured User & Group ID Ranges

Retrieve configured UID/GID allocation ranges for regular and system accounts.

```bash
awk '$1~/^(UID_MIN|UID_MAX|SYS_UID_MIN|SYS_UID_MAX|GID_MIN|GID_MAX|SYS_GID_MIN|SYS_GID_MAX)$/ {print $1,$2}' /etc/login.defs
```

**Notes:** Allocation defaults do not reliably classify existing human or service accounts. Missing values may use tool-specific defaults.

**References:** [login.defs(5)](https://man7.org/linux/man-pages/man5/login.defs.5.html)

## LIN-ACC-005 — Configured Login Shells

Retrieve local account shell counts and the shell list configured in /etc/shells.

```bash
bash Linux/scripts/account-management.sh --check-id LIN-ACC-005
```

**Notes:** Run from the repository root. Shell configuration does not establish authentication or interactive access; an empty shell field normally means /bin/sh. An unreadable or absent /etc/shells produces partial evidence.

**References:** [shells(5)](https://man7.org/linux/man-pages/man5/shells.5.html)

## LIN-ACC-006 — Duplicate Local User & Group IDs

Identify repeated numeric UID and GID assignments in the local account files.

```bash
bash Linux/scripts/account-management.sh --check-id LIN-ACC-006
```

**Notes:** Run from the repository root. Duplicate IDs or split group entries may be intentional. This is not a full account-database consistency check.

**References:** [passwd(5)](https://man7.org/linux/man-pages/man5/passwd.5.html)

## LIN-ACC-007 — Selected Account Password Status

Inspect the password status of one explicitly selected local account without printing its password hash.

```bash
passwd -S -- exampleuser
```

**Notes:** Manual only. Replace exampleuser with an authorized local account. May require elevated privileges for another account and may invoke normal NSS lookups. A locked password is not equivalent to a disabled account; other authentication mechanisms may remain available. No password or lock changes.

**References:** [passwd(1)](https://man7.org/linux/man-pages/man1/passwd.1.html)

## LIN-ACC-008 — Selected Account Home Directory

Review the configured home path for a selected local account and inspect the ownership and mode of that directory.

```bash
awk -F: -v user='exampleuser' '$1==user {print $1,$6}' /etc/passwd
```

After verifying the actual path and confirming it is in authorized local scope, inspect it explicitly:

```bash
stat -c '%n | %F | mode=%a uid=%u gid=%g' -- /home/exampleuser
```

**Notes:** Manual only. Replace the account and path with the intended values. Do not automatically traverse or access remote/automounted homes. This does not calculate effective access or recursively enumerate files.

**References:** [GNU stat](https://www.gnu.org/software/coreutils/manual/html_node/stat-invocation.html)
