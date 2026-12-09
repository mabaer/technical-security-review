# File System Security

Draft. Target: common Linux distributions; Bash 4+ for optional collection. Use approved local paths and trusted native tools only. No configuration changes, automatic elevation, external communication or recursive scans intended. Run script invocations from the repository root.

## LIN-FS-001 — Live Mount Security Flags

Report selected per-mount VFS flags for standard security-relevant mountpoints.

```bash
bash Linux/scripts/file-system-security.sh --check-id LIN-FS-001
```

**Notes:** Default. Reads /proc/self/mountinfo only; exact mountpoint entries, no inherited-mount inference. No device sources, arbitrary mount options or filesystem traversal. Current mount namespace only.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/proc_pid_mountinfo.5.html)

## LIN-FS-002 — Configured Mount Security Flags

Report allowlisted fstab flags for standard security-relevant target paths.

```bash
bash Linux/scripts/file-system-security.sh --check-id LIN-FS-002
```

**Notes:** Default. Literal standard fstab entries only; not a full parser. No sources, credentials or arbitrary options. Compare live state and systemd mount overrides separately.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/fstab.5.html)

## LIN-FS-003 — Security-Relevant File Metadata

Inspect ownership and modes of selected fixed local configuration paths.

```bash
bash Linux/scripts/file-system-security.sh --check-id LIN-FS-003
```

**Notes:** Default. Metadata only, no file contents. Final symlinks not followed. Confirm fixed /etc paths are local and not automounted before running; ACLs and parent directory permissions not evaluated.

**References:** [Documentation](https://www.gnu.org/software/coreutils/manual/html_node/stat-invocation.html)

## LIN-FS-004 — Temporary Directory Metadata

Inspect numeric ownership and permissions for conventional temporary directories.

```bash
bash Linux/scripts/file-system-security.sh --check-id LIN-FS-004
```

**Notes:** Opt-in. Opt-in; confirm paths and intermediate components are approved local storage, not automounts. Does not enumerate directory contents or resolve final symlinks.

**References:** [Documentation](https://www.gnu.org/software/coreutils/manual/html_node/stat-invocation.html)

## LIN-FS-005 — Selected File ACL

Inspect POSIX ACLs with numeric IDs for an explicitly selected path.

```bash
getfacl -n -P -- /path/to/approved/file
```

**Notes:** Manual. Manual only; confirm target is local and authorized. No recursive listing or ACL modification. ACL support and effective access depend on filesystem and identity context.

**References:** [Documentation](https://man7.org/linux/man-pages/man1/getfacl.1.html)

## LIN-FS-006 — World-Writable Files in Selected Directory

Review world-writable regular files in one explicitly selected local directory.

```bash
find -P /path/to/approved/directory -xdev -maxdepth 1 -type f -perm -0002 -printf '%m %U:%G %p\n'
```

**Notes:** Manual. Manual only; confirm directory is local, not an automount, and enumeration is acceptable. No recursion beyond direct children. No automatic vulnerability verdict.

**References:** [Documentation](https://www.gnu.org/software/findutils/manual/html_mono/find.html)

## LIN-FS-007 — Selected Mount Effective Options

Inspect the effective mount entry for an explicitly chosen existing local path.

```bash
findmnt --kernel --target /path/to/approved/directory -o TARGET,FSTYPE,VFS-OPTIONS
```

**Notes:** Manual. Manual only; confirm path is local and not automounted. Avoid unrestricted OPTIONS or SOURCE output, which can expose infrastructure or credentials.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/findmnt.8.html)
