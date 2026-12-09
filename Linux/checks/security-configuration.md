# General Security Configuration

Draft. Target: common Linux distributions; Bash 4+ for optional collection. Use approved local paths and trusted native tools only. No configuration changes, automatic elevation, external communication or recursive scans intended. Run script invocations from the repository root.

## LIN-CFG-001 — Selected Kernel Boot Security Parameters

Report only recognized security-related kernel command-line flags.

```bash
bash Linux/scripts/security-configuration.sh --check-id LIN-CFG-001
```

**Notes:** Default. No full command line or unknown values returned. Absence of a flag is not an effective configuration verdict; bootloader configuration can differ. Current visible kernel only.

**References:** [Documentation](https://docs.kernel.org/admin-guide/sysctl/kernel.html)

## LIN-CFG-002 — Core Dump Routing and Limits

Classify the live core dump route without exposing handler arguments, and report selected numeric limits.

```bash
bash Linux/scripts/security-configuration.sh --check-id LIN-CFG-002
```

**Notes:** Default. No core files, handler commands or paths retrieved. Shell limit applies only to this collector context; systemd and application policy can differ.

**References:** [Documentation](https://docs.kernel.org/admin-guide/sysctl/kernel.html)

## LIN-CFG-003 — Persistent Sysctl Configuration Metadata

Report standard persistent sysctl configuration path metadata.

```bash
bash Linux/scripts/security-configuration.sh --check-id LIN-CFG-003
```

**Notes:** Default. No file contents, includes or settings applied. Does not establish effective configuration or ordering. Final symlinks not followed.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/sysctl.d.html)

## LIN-CFG-004 — Current Shell Resource Limits

Retrieve current shell soft and hard limits for core size, open files and processes.

```bash
ulimit -Sc; ulimit -Hc; ulimit -Sn; ulimit -Hn; ulimit -Su; ulimit -Hu
```

**Notes:** Default. Current assessment shell only; not global or service-specific policy. No changes to limits.

**References:** [Documentation](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html)

## LIN-CFG-005 — Security-Relevant Kernel Settings

Read selected live numeric controls for SysRq, core dumps, protected FIFOs and regular files.

```bash
bash Linux/scripts/security-configuration.sh --check-id LIN-CFG-005
```

**Notes:** Default. Fixed procfs paths only. Missing interfaces may reflect kernel or container limitations; no automatic verdict. Complements LIN-PRO-006.

**References:** [Documentation](https://docs.kernel.org/admin-guide/sysctl/fs.html)

## LIN-CFG-006 — Selected Persistent Sysctl Policy

Review a selected sysctl configuration file for relevant values.

```bash
sed -n '1,120p' /etc/sysctl.conf
```

**Notes:** Manual. Manual only; choose authorized local file, avoid unrelated content or secrets. Review drop-in precedence and compare with live values. Never run sysctl --system or sysctl -p for collection.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/sysctl.d.html)

## LIN-CFG-007 — Selected Login Resource Limits Policy

Review configured login resource limits for selected users or groups.

```bash
sed -n '1,120p' /etc/security/limits.conf
```

**Notes:** Manual. Manual only; review local policy and applicable limits.d snippets, redact unrelated identities. PAM limits do not necessarily apply to systemd services.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/limits.conf.5.html)

## LIN-CFG-008 — Selected Service Core Dump Policy

Review selected service core limit and local coredump configuration metadata.

```bash
systemctl --system --no-pager show example.service -p LimitCORE -p LimitCORESoft
```

**Notes:** Manual. Manual only; select an already-loaded approved unit. Inspect applicable coredump.conf policy locally; never retrieve dump contents or generate a crash.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html)
