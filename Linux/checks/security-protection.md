# Security Protection

Draft. Target: common Linux distributions; Bash 4+ for optional collection. Local kernel, policy and service metadata only; no policy loads, scans, test detections, service activation, external agent requests or elevation. Missing interfaces may reflect container or permission boundaries. Run script invocations from the repository root.

## LIN-PRO-001 — Active Linux Security Modules (LSM)

Retrieve the active LSM names exposed through securityfs.

```bash
cat /sys/kernel/security/lsm
```

**Notes:** Requires a visible securityfs interface. Missing or restricted securityfs does not imply absence of LSMs. Active module names do not establish policy enforcement.

**References:** [Documentation](https://docs.kernel.org/security/lsm.html)

## LIN-PRO-002 — SELinux Runtime Enforcement

Retrieve the running SELinux enforcement mode.

```bash
getenforce
```

**Notes:** Requires the SELinux utility and a visible kernel interface. Disabled, Permissive and Enforcing have distinct meanings; container visibility can differ from host state. No policy changes.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/getenforce.8.html)

## LIN-PRO-003 — SELinux Persistent Configuration

Retrieve allowlisted SELINUX and SELINUXTYPE settings from the standard configuration file.

```bash
bash Linux/scripts/security-protection.sh --check-id LIN-PRO-003
```

**Notes:** Explicit configuration only; does not determine the live state or boot overrides. Nonstandard values are withheld and reported as partial. No policy files are loaded.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/selinux_config.5.html)

## LIN-PRO-004 — AppArmor Kernel Status

Retrieve the visible AppArmor kernel enabled parameter.

```bash
cat /sys/module/apparmor/parameters/enabled
```

**Notes:** An enabled module does not establish profile coverage or enforcing mode for a process. Missing interface is unknown; review detailed status separately.

**References:** [Documentation](https://manpages.debian.org/testing/apparmor/apparmor_status.8.en.html)

## LIN-PRO-005 — Kernel Lockdown Status

Retrieve visible kernel lockdown modes and the currently selected mode.

```bash
cat /sys/kernel/security/lockdown
```

**Notes:** The active mode is normally bracketed. Requires visible securityfs; absence is not evidence that lockdown is disabled. No changes.

**References:** [Documentation](https://man7.org/linux/man-pages/man7/kernel_lockdown.7.html)

## LIN-PRO-006 — Kernel Security Hardening Settings

Retrieve selected live kernel and memory protection parameters.

```bash
bash Linux/scripts/security-protection.sh --check-id LIN-PRO-006
```

**Notes:** Reads fixed procfs paths only. Missing optional features are explicitly reported; persistent configuration, boot parameters, distribution defaults and application requirements need separate review.

**References:** [Documentation](https://www.kernel.org/doc/html/latest/admin-guide/sysctl/kernel.html)

## LIN-PRO-007 — Current Process Security Restrictions

Retrieve NoNewPrivs and seccomp fields for the assessment shell.

```bash
awk '/^(NoNewPrivs|Seccomp|Seccomp_filters):/' /proc/$$/status
```

**Notes:** Only the current shell/process context is examined, not every process or kernel-wide support. No process arguments, environment or capability masks are collected.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/proc_pid_status.5.html)

## LIN-PRO-008 — Endpoint Protection Service Inventory

Retrieve selected state fields for a limited list of known endpoint security services.

```bash
bash Linux/scripts/security-protection.sh --check-id LIN-PRO-008
```

**Notes:** Opt-in. Requires an already running local systemd system manager. Service names are candidates only; installed, loaded or running does not imply healthy, onboarded or enforcing. No service activation, agent API calls or external connections.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)

## LIN-PRO-009 — Detailed AppArmor Enforcement Status

Review loaded profiles and reported enforcement and process confinement.

```bash
aa-status
```

**Notes:** Manual only. May require privileges and inspect processes; output can disclose executable names and profiles. Do not load, reload or change profiles.

**References:** [Documentation](https://manpages.debian.org/testing/apparmor/apparmor_status.8.en.html)

## LIN-PRO-010 — Integrity Measurement & Appraisal Indicators

Review visible IMA interfaces and counts without retrieving measurement entries.

```bash
ls -ld /sys/kernel/security/ima /sys/kernel/security/integrity/ima
# Choose the existing path on the approved host:
cat /sys/kernel/security/ima/runtime_measurements_count
cat /sys/kernel/security/ima/violations
```

**Notes:** Manual only. Paths and visibility vary by kernel; select the existing IMA directory. Counts and interface availability do not establish appraisal policy or remote attestation. Do not read measurement logs or policy contents as part of this procedure.

**References:** [Documentation](https://docs.kernel.org/security/ima-templates.html)

## LIN-PRO-011 — Microsoft Defender for Endpoint Health

Retrieve selected vendor-reported health and antivirus enforcement fields.

```bash
mdatp health --field healthy
mdatp health --field real_time_protection_enabled
mdatp health --field antivirus_enforcement_level
```

**Notes:** Manual only. Requires installed and running MDE; confirm approved agent interaction. Field availability depends on version. Avoid full health dumps, diagnostic bundles, connectivity tests, scans, configuration changes or cloud queries. Local status is not proof of central reporting.

**References:** [Documentation](https://learn.microsoft.com/en-us/defender-endpoint/health-status)
