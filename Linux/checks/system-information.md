# System Information

Draft. Target: common Linux distributions; Bash 4+ for the optional script. Commands are local, read-only and use visible configuration only. Missing files or settings are not proof of disabled controls.

## LIN-SYS-001 — Operating System Distribution & Version

Retrieve selected operating system identification fields without sourcing the configuration file.

```bash
f=/etc/os-release
[ -e "$f" ] || f=/usr/lib/os-release
awk '/^(ID|ID_LIKE|NAME|PRETTY_NAME|VERSION|VERSION_ID|VERSION_CODENAME|BUILD_ID|VARIANT_ID)=/' "$f"
```

**Notes:** Container images may report a different distribution from their host. Missing fields are not proof of an unsupported release.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/os-release.html)

## LIN-SYS-002 — Running Kernel & Architecture

Retrieve the running kernel release and machine architecture.

```bash
uname -srm
```

**Notes:** The running kernel version alone does not establish patch status.

**References:** [Documentation](https://man7.org/linux/man-pages/man1/uname.1.html)

## LIN-SYS-003 — Local Hostname

Retrieve the hostname in the current UTS namespace.

```bash
uname -n
```

**Notes:** May identify internal infrastructure; no DNS lookup is performed.

**References:** [Documentation](https://man7.org/linux/man-pages/man1/uname.1.html)

## LIN-SYS-004 — Boot Time & Uptime

Retrieve uptime in seconds and the reported boot time as Unix epoch seconds.

```bash
awk 'NR==1 {print "UptimeSeconds: " $1}' /proc/uptime
awk '$1=="btime" {print "BootTimeEpoch: " $2}' /proc/stat
```

**Notes:** Procfs values reflect the visible environment and may differ in containers.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/proc_uptime.5.html)

## LIN-SYS-005 — CPU & Memory Information

Retrieve basic processor and memory information without hardware serial numbers.

```bash
getconf _NPROCESSORS_ONLN
awk '/^(MemTotal|MemAvailable|SwapTotal):/' /proc/meminfo
```

**Notes:** These values may not reflect effective cgroup limits.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/proc_meminfo.5.html)

## LIN-SYS-006 — Init Process Context

Retrieve the command name of PID 1 in the visible process namespace.

```bash
cat /proc/1/comm
```

**Notes:** This is not proof of the init system used by the underlying host.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/proc_pid_comm.5.html)

## LIN-SYS-007 — Virtualization & Container Context

Inspect virtualization detection where systemd tooling is installed.

```bash
systemd-detect-virt
```

**Notes:** Manual only. Exit code 1 can mean no virtualization was detected; detection is not exhaustive and does not establish isolation.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemd-detect-virt.html)
