# Logging & Auditing

Draft. Target: common Linux distributions; Bash 4+ for optional collection. Standard local configuration and runtime metadata only; no event payloads, rule loading, log rotation, service restarts or destination tests. Treat configuration and paths as sensitive. Configured logging, operational state, retention and verified SIEM delivery are separate evidence. Run script invocations from the repository root.

## LIN-LOG-001 — Auditd Configuration & Retention

Retrieve selected audit daemon settings for disk usage, retention, failure handling and queue behavior.

```bash
bash Linux/scripts/logging-and-auditing.sh --check-id LIN-LOG-001
```

**Notes:** Selected scalar values only; paths, executable arguments and other arbitrary values are excluded. Does not establish running configuration.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/auditd.conf.5.html)

## LIN-LOG-002 — Kernel Audit Runtime Status

Retrieve current kernel audit status and backlog/lost counters.

```bash
auditctl -s
```

**Notes:** Requires auditctl and kernel audit permissions (often CAP_AUDIT_CONTROL). Read-only status request; may create audit records. Errors are not interpreted as auditing disabled.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/auditctl.8.html)

## LIN-LOG-003 — Persistent Audit Rule File Metadata

Retrieve numeric ownership and modes for standard audit rule files and candidate drop-ins.

```bash
bash Linux/scripts/logging-and-auditing.sh --check-id LIN-LOG-003
```

**Notes:** No rules or events are read; candidate files need not be active. Alternate locations and includes are not resolved.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/augenrules.8.html)

## LIN-LOG-004 — Active Kernel Audit Rules

List currently loaded kernel audit rules.

```bash
auditctl -l
```

**Notes:** Manual only. Requires audit permissions. Rules can disclose paths and filter values; inspect only approved output. No rule changes or reload.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/auditctl.8.html)

## LIN-LOG-005 — Journald Storage & Retention Configuration

Retrieve selected explicit journald settings from standard main files and candidate drop-ins.

```bash
bash Linux/scripts/logging-and-auditing.sh --check-id LIN-LOG-005
```

**Notes:** Inventory, not merged effective configuration. Main-file selection, drop-in precedence, masks, defaults, namespace and service overrides need review. No event payloads.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/journald.conf.html)

## LIN-LOG-006 — Journal Disk Usage

Retrieve disk usage of accessible journal files.

```bash
journalctl --disk-usage
```

**Notes:** Manual only. May inspect journal files and incur storage I/O. Does not display event contents or guarantee retention duration; restricted access can limit results. Do not vacuum, rotate or flush.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html)

## LIN-LOG-007 — Logging Service Status

Retrieve selected state properties for common logging and forwarding services.

```bash
bash Linux/scripts/logging-and-auditing.sh --check-id LIN-LOG-007
```

**Notes:** Requires a running systemd system manager. Includes a small allowlist of common unit names; vendor and custom agents may be missed. No service activation, restart or log retrieval.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)

## LIN-LOG-008 — Syslog Configuration File Metadata

Inventory standard rsyslog and syslog-ng configuration files and candidate drop-ins.

```bash
bash Linux/scripts/logging-and-auditing.sh --check-id LIN-LOG-008
```

**Notes:** Opt-in. File metadata only; names may disclose internal details. No recursive enumeration, include resolution or raw configuration values.

**References:** [Documentation](https://docs.rsyslog.com/doc/configuration/index.html)

## LIN-LOG-009 — Remote Log Forwarding Configuration

Review configured destinations, transport, TLS authentication, filters and queue/retry behavior in the relevant local forwarding configuration.

```bash
sed -n '1,200p' /etc/rsyslog.conf
# Or, on syslog-ng systems:
sed -n '1,200p' /etc/syslog-ng/syslog-ng.conf
```

**Notes:** Manual only. Select the applicable daemon and follow authorized local includes individually; continue beyond 200 lines if needed. Review rsyslog omfwd, legacy @/@@ destinations, syslog-ng destination/log paths, and vendor agents separately. Redact credentials, tokens and sensitive endpoints. No connection tests or test events; verify delivery separately in SIEM.

**References:** [Documentation](https://docs.rsyslog.com/doc/configuration/modules/omfwd.html)

## LIN-LOG-010 — Logrotate Configuration

Inspect global and applicable service-specific rotation, retention and file creation settings.

```bash
sed -n '1,200p' /etc/logrotate.conf
```

**Notes:** Manual only. Follow authorized local includes and remaining lines; inspect rotate, frequency, size, compress, create, su and script hooks without executing them. Do not invoke rotation.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/logrotate.8.html)

## LIN-LOG-011 — Audit Plugin Configuration Metadata

Inventory standard audit plugin configuration paths and candidate files.

```bash
bash Linux/scripts/logging-and-auditing.sh --check-id LIN-LOG-011
```

**Notes:** Opt-in. Metadata only; does not establish plugin activation or forwarding. Custom plugin_dir settings require manual review.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/auditd-plugins.5.html)

## LIN-LOG-012 — Persistent Audit Rules

Inspect persistent rules and compare against loaded rules.

```bash
sed -n '1,200p' /etc/audit/audit.rules
```

**Notes:** Manual only. Review authorized .rules files under /etc/audit/rules.d individually, order and remaining lines. Do not run augenrules or auditctl -R to load rules. Redact sensitive rule fields.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/augenrules.8.html)
