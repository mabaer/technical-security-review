# Patch Management

Draft. Target: common Linux distributions; Bash 4+ for optional collection. Use approved local paths and trusted native tools only. No configuration changes, automatic elevation, external communication or recursive scans intended. Run script invocations from the repository root.

## LIN-PAT-001 — Local Package Manager Availability

Identify supported native package query tools on PATH.

```bash
bash Linux/scripts/patch-management.sh --check-id LIN-PAT-001
```

**Notes:** Default. Tool availability does not establish which package database is authoritative. No package manager is invoked.

**References:** [Documentation](https://manpages.debian.org/trixie/dpkg/dpkg-query.1.en.html)

## LIN-PAT-002 — Installed Package Inventory (dpkg)

Return package name, version and architecture for dpkg records in installed state.

```bash
bash Linux/scripts/patch-management.sh --check-id LIN-PAT-002
```

**Notes:** Opt-in. Opt-in; potentially large and sensitive. Local database only; includes no descriptions, scripts or package file contents. Does not cover snap, Flatpak, language package managers or containers.

**References:** [Documentation](https://manpages.debian.org/trixie/dpkg/dpkg-query.1.en.html)

## LIN-PAT-003 — Installed Package Inventory (RPM)

Query the existing local RPM database for installed package versions and architectures.

```bash
rpm -qa --qf '%{NAME}\t%{EPOCHNUM}:%{VERSION}-%{RELEASE}\t%{ARCH}\n'
```

**Notes:** Manual. Manual only; confirm an existing database, trusted RPM configuration and acceptable local DB locking/cache behavior. Do not initialize or rebuild a database. No repository query intended.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/rpm.8.html)

## LIN-PAT-004 — Installed Kernel Packages (dpkg)

Return selected installed kernel image package records on dpkg systems.

```bash
bash Linux/scripts/patch-management.sh --check-id LIN-PAT-004
```

**Notes:** Default. Package names are distribution-dependent; running kernel may differ or belong to the container host. No update availability conclusion.

**References:** [Documentation](https://manpages.debian.org/trixie/dpkg/dpkg-query.1.en.html)

## LIN-PAT-005 — Package Repository Configuration Metadata

Report metadata for standard package repository configuration locations.

```bash
bash Linux/scripts/patch-management.sh --check-id LIN-PAT-005
```

**Notes:** Default. Does not read repository URLs, proxy credentials, tokens or configuration contents. Custom paths not covered. Final symlinks are not dereferenced.

**References:** [Documentation](https://manpages.debian.org/trixie/apt/sources.list.5.en.html)

## LIN-PAT-006 — APT Automatic Update Configuration Indicators

Return allowlisted numeric APT periodic settings from candidate configuration snippets.

```bash
bash Linux/scripts/patch-management.sh --check-id LIN-PAT-006
```

**Notes:** Default. Literal single-line candidates only; not a full APT configuration parser, no include resolution or hook execution. Does not establish unattended upgrade coverage or successful execution.

**References:** [Documentation](https://manpages.debian.org/trixie/unattended-upgrades/unattended-upgrades.8.en.html)

## LIN-PAT-007 — Reboot Required Marker

Check visibility of the conventional Debian/Ubuntu reboot-required marker.

```bash
bash Linux/scripts/patch-management.sh --check-id LIN-PAT-007
```

**Notes:** Default. Only positive marker presence is evidence of this convention. Missing marker is not evidence that reboot is unnecessary; other distributions use different mechanisms. No file contents read.

**References:** [Documentation](https://manpages.debian.org/trixie/dpkg/dpkg-query.1.en.html)

## LIN-PAT-008 — Selected Cached Package Candidate

Review local APT candidate version for an explicitly selected package.

```bash
apt-cache -o Dir::Cache::pkgcache= -o Dir::Cache::srcpkgcache= policy example-package
```

**Notes:** Manual. Manual only; replace example-package. Uses locally available metadata, potentially stale; may disclose repository origins. No refresh or installation. Check trusted configuration first.

**References:** [Documentation](https://manpages.debian.org/trixie/apt/sources.list.5.en.html)

## LIN-PAT-009 — Repository Trust and Signature Policy

Review package repository trust policy without refreshing repositories.

```bash
stat -c '%n | %F | mode=%a uid=%u gid=%g' -- /etc/apt/sources.list.d /etc/yum.repos.d /etc/zypp/repos.d
```

**Notes:** Manual. Manual only; use applicable paths. Inspect approved files locally for Signed-By, Trusted, gpgcheck, repo_gpgcheck and TLS settings; redact URLs, credentials and keys. No trust changes or network calls.

**References:** [Documentation](https://manpages.debian.org/trixie/apt/apt-secure.8.en.html)

## LIN-PAT-010 — Package Update History

Review available local package history metadata.

```bash
stat -c '%n | %s bytes | modified=%y' -- /var/log/dpkg.log /var/log/apt/history.log /var/log/dnf.log /var/log/zypp/history
```

**Notes:** Manual. Manual only; use applicable existing paths. Review selected history entries locally if approved; command lines or paths may expose secrets. No automatic log collection.

**References:** [Documentation](https://manpages.debian.org/trixie/dpkg/dpkg-query.1.en.html)

## LIN-PAT-011 — Current Security Update Availability

Compare installed versions with current vendor security advisories.

```bash
uname -r
```

**Notes:** Manual. Manual only. Select the applicable vendor advisory service and an explicitly authorized refresh procedure if required. Repository refresh communicates externally and can modify local caches; it is not part of TSR collection. Account for backports and vendor package revisions.

**References:** [Documentation](https://manpages.debian.org/trixie/dpkg/dpkg-query.1.en.html)
