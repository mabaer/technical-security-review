# Services & Features

Draft. Target: common Linux distributions; Bash 4+ for optional collection. Use approved local paths and trusted native tools only. No configuration changes, automatic elevation, external communication or recursive scans intended. Run script invocations from the repository root.

## LIN-SVC-001 — Installed System Service Units

List installed system service unit names and enablement states.

```bash
systemctl --system --no-pager --no-legend list-unit-files --type=service
```

**Notes:** Default. Requires an already running local systemd system manager for automated collection. Unit files may include templates; enabled is not running. No service activation.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)

## LIN-SVC-002 — Loaded System Service States

List loaded system services and their load, active and sub states.

```bash
systemctl --system --no-pager --no-legend --plain list-units --type=service --all
```

**Notes:** Default. Automated output excludes descriptions. Snapshot of loaded units only, not a complete process or service inventory.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)

## LIN-SVC-003 — Socket and Timer Unit Inventory

List installed socket and timer unit names and enablement states.

```bash
systemctl --system --no-pager --no-legend list-unit-files --type=socket,timer
```

**Notes:** Default. Does not inspect listening addresses, timer payloads or next-run times. Installed units may be inactive.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)

## LIN-SVC-004 — Scheduled Task Configuration Metadata

Inspect metadata for standard system cron files and drop-in directories.

```bash
bash Linux/scripts/services-and-features.sh --check-id LIN-SVC-004
```

**Notes:** Opt-in. Opt-in; fixed paths only, no content, user crontabs or recursive traversal. Paths must be local and approved; final symlinks are not dereferenced.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/crontab.5.html)

## LIN-SVC-005 — Legacy Init Service Inventory

Review standard SysV init script names and metadata.

```bash
ls -ld -- /etc/init.d/*
```

**Notes:** Manual. Manual only; confirm local paths and applicability. Does not execute scripts or establish running state.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)

## LIN-SVC-006 — Selected Service Security Properties

Retrieve selected service sandboxing and identity properties from a local systemd manager.

```bash
systemctl --system --no-pager show example.service \
    -p User -p Group -p DynamicUser -p NoNewPrivileges \
    -p ProtectSystem -p ProtectHome -p PrivateTmp -p PrivateDevices \
    -p ProtectKernelTunables -p ProtectKernelModules -p RestrictSUIDSGID
```

**Notes:** Manual. Manual only; replace example.service with an approved already-loaded unit. Do not query arbitrary properties such as Environment or ExecStart. Properties are manager-reported settings, not proof of actual process confinement.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html)

## LIN-SVC-007 — Selected Timer Schedule

Review timer scheduling and the triggered unit.

```bash
systemctl --system --no-pager show example.timer -p Unit -p NextElapseUSecRealtime -p LastTriggerUSec -p Persistent
```

**Notes:** Manual. Manual only; choose an authorized loaded timer. No service start or trigger. Realtime fields do not cover every monotonic schedule.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)

## LIN-SVC-008 — Selected Scheduled Task Policy

Review one explicitly selected cron configuration locally.

```bash
sed -n '1,120p' /etc/crontab
```

**Notes:** Manual. Manual only; inspect locally after confirming the path is approved. Commands, arguments and environment entries may contain secrets; do not retain raw output. No tasks are executed.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/crontab.5.html)
