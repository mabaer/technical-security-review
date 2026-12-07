# Technical Security Review

A practical, platform-independent collection of commands and scripts for gathering security-relevant configuration data during technical security assessments.

## Purpose

This repository is intended for security professionals, auditors, system administrators and engineers performing authorized configuration reviews. It provides a reference for collecting technical evidence, whether reviewing a single security setting or assessing an entire platform.

Typical use cases include reviewing password policies, administrative privileges, authentication settings, logging configurations, encryption settings and other security controls.

The primary focus is evidence collection, not automated compliance scoring, vulnerability exploitation or remediation. Collected information requires manual interpretation in the context of the assessed environment and applicable security requirements.

## Platforms

| Platform | Status | Location |
| --- | --- | --- |
| Microsoft Windows | Existing collection (legacy; validation pending) | [Windows](Windows/) |
| Microsoft SQL Server | Existing collection (legacy; validation pending) | [MSSQL](MSSQL/) |
| Linux / Unix | Planned | — |
| MySQL / MariaDB | Planned | — |
| PostgreSQL | Planned | — |
| SAP (e.g. AS ABAP and HANA) | Planned | — |

Additional operating systems, databases, enterprise applications and infrastructure platforms may be added over time. Planned coverage does not imply a release commitment.

## Design principles

The project aims to follow these principles as existing collections are reviewed and new checks are introduced:

- **Collection first:** Gather observable configuration data rather than assign risk ratings or compliance verdicts.
- **Read-only by design:** Avoid intentional changes to target configurations. Collection may still generate logs, local output files, resource usage or other operational side effects.
- **Modular checks:** Make individual commands and queries understandable and independently usable wherever practical.
- **Native tooling:** Prefer platform-native commands, shells, management interfaces and queries with minimal external dependencies.
- **Transparency:** Document purpose, applicability, prerequisites, required privileges, output and relevant limitations.
- **Least privilege and data minimization:** Collect only the evidence needed for the assessment and avoid retrieving secrets or credential material unnecessarily.
- **No automatic remediation:** Do not apply configuration changes or hardening measures.

These are design goals, not a guarantee that every existing script already meets them.

## Usage

### Targeted configuration review

Browse the relevant platform directory, inspect the available scripts and identify the commands or queries relevant to your assessment. Review dependencies, variables and required privileges before extracting and running individual commands.

### Broader configuration review

Where a collection script is provided, inspect its complete contents before executing it. Confirm that all checks are in scope, that the target platform and version are compatible, and that the required privileges and operational impact are acceptable.

### Getting the repository

```sh
git clone https://github.com/mabaer/technical-security-review.git
cd technical-security-review
```

There is no universal entry point or shared runtime. Execution requirements depend on the platform and the selected script.

## Evidence handling and interpretation

Collected output may contain confidential configuration details, internal hostnames, usernames, access-control information or other sensitive data. Store and transfer evidence securely, restrict access and sanitize it before sharing. Do not upload assessment output to this repository.

Missing output, insufficient privileges, unsupported versions and collection errors must not be interpreted as evidence that a security control is absent or compliant. Validate results against the actual environment and relevant documentation or assessment criteria.

## Project status

This is a personal, evolving reference collection maintained on a best-effort basis. Existing scripts may be outdated, incomplete, untested on newer versions or unsuitable for particular environments. No maintenance schedule, platform support commitment or response time is guaranteed.

## Safety and authorization

Use these materials only on systems for which you have explicit authorization and within the agreed assessment scope. Review all commands before execution and test in a suitable non-production environment wherever possible. Use at your own risk; the materials are provided as is, without warranty, subject to the applicable license and mandatory law.

See the [Security Policy](SECURITY.md) for additional guidance and vulnerability reporting information.

## Contributions

External contributions, feature requests and unsolicited pull requests are not currently being accepted. See [CONTRIBUTING.md](CONTRIBUTING.md) for details.

## License

See [LICENSE](LICENSE) for the applicable license terms, including warranty and liability provisions.
