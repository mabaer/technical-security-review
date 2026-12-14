# Technical Security Review

A practical, platform-independent collection of commands, queries and scripts for technical security configuration reviews and operational security analytics.

## Purpose

This repository is intended for security professionals, auditors, system administrators and engineers performing authorized configuration reviews. It provides a reference for collecting technical evidence, whether reviewing a single security setting or assessing an entire platform.

Typical use cases include reviewing password policies, administrative privileges, authentication settings, logging configurations, encryption settings and other security controls.

The primary focus of the Security Review collection is evidence collection, not automated compliance scoring, vulnerability exploitation or remediation. Collected information requires manual interpretation in the context of the assessed environment and applicable security requirements. The separate [Operational Query Collection](SIEM/README.md#operational-query-collection) provides read-only query templates and operational investigation references for authorized SOC and incident response work.

## Platforms

| Platform | Status | Location |
| --- | --- | --- |
| Microsoft Windows | Implemented (PowerShell syntax passed; runtime validation pending) | [Windows](Windows/) |
| Microsoft SQL Server | Implemented (syntax and runtime validation pending) | [MSSQL](MSSQL/) |
| Linux | Implemented (Bash syntax and initial Debian container tests passed; broader validation pending) | [Linux](Linux/) |
| Other Unix platforms | Planned | — |
| MySQL / MariaDB | Implemented (static review; native syntax and runtime validation pending) | [MySQL](MySQL/) |
| PostgreSQL | Implemented (static review; native syntax and runtime validation pending) | [PostgreSQL](PostgreSQL/) |
| SAP AS ABAP | Implemented (manual-only; static review, live validation pending) | [SAP AS ABAP](SAP/ABAP/) |
| SAP HANA | Implemented (static review and offline collector tests; native validation pending) | [SAP HANA](SAP/HANA/) |
| Active Directory | Implemented (static review; native PowerShell and AD runtime validation pending) | [Active Directory](Identity/Active-Directory/) |
| Microsoft Entra ID | Implemented (static review; native PowerShell and Graph runtime validation pending) | [Microsoft Entra ID](Identity/Microsoft-Entra-ID/) |
| Microsoft 365 | Implemented (static review; native PowerShell and workload validation pending) | [Microsoft 365](Cloud/Microsoft-365/) |
| Microsoft Azure | Implemented (static review; native PowerShell and Azure runtime validation pending) | [Azure](Cloud/Azure/) |
| AWS | Implemented (static review and offline collector tests; native CLI and AWS runtime validation pending) | [AWS](Cloud/AWS/) |
| Microsoft Sentinel | Implemented (static review; native PowerShell and Sentinel runtime validation pending) | [Microsoft Sentinel](SIEM/Microsoft-Sentinel/) |
| Operational Query Collection | Sentinel package 1 implemented (static review; native validation pending) | [SIEM query collection](SIEM/README.md#operational-query-collection) |

The thirteen implemented configuration review platform collections contain 1,542 documented checks (635 automated, including opt-in, and 907 manual-only). Operational queries are counted separately; 20 Microsoft Sentinel operational queries are documented (18 templates, 2 ready-to-run; native execution pending). See the [SAP collection overview](SAP/README.md) for the application and database layers and the [Identity collection overview](Identity/README.md) for directory and cloud identity coverage, the [Cloud collection overview](Cloud/README.md) for cloud workloads and infrastructure, and the [SIEM collection overview](SIEM/README.md) for Sentinel and the operational query roadmap.

Additional operating systems, databases, enterprise applications and infrastructure platforms may be added over time. Planned coverage does not imply a release commitment.

The future, separate AI Security Assessment project may reuse the same methodology for configuration reviews and explicitly scoped behavioral tests; see [AI Assessment Outlook](docs/AI_ASSESSMENT_OUTLOOK.md).

## Design principles

The project follows these design goals as new checks are introduced:

- **Collection first:** Gather observable configuration data rather than assign risk ratings or compliance verdicts.
- **Read-only by design:** Avoid intentional changes to target configurations. Collection may still generate logs, local output files, resource usage or other operational side effects.
- **Documentation first, automation optional:** A useful standalone command or query may be added without implementing a script.
- **Modular checks:** Make individual commands and queries understandable and independently usable wherever practical.
- **Native tooling:** Prefer platform-native commands, shells, management interfaces and queries with minimal external dependencies.
- **Transparency:** Keep individual checks concise; document common prerequisites centrally and material exceptions next to the command.
- **Least privilege and data minimization:** Collect only the evidence needed for the assessment and avoid retrieving secrets or credential material unnecessarily.
- **No automatic remediation:** Do not apply configuration changes or hardening measures.

These are design goals, not guarantees. See the [design principles](docs/DESIGN_PRINCIPLES.md), [lightweight check template](docs/CHECK_TEMPLATE.md) and [extended test template](docs/EXTENDED_TEST_TEMPLATE.md).

## Usage

### Targeted configuration review

Browse the relevant platform directory, inspect the available scripts and identify the commands or queries relevant to your assessment. Review dependencies, variables and required privileges before extracting and running individual commands.

### Broader configuration review

Where a collection script is provided, inspect its complete contents before executing it. Confirm that all checks are in scope, that the target platform and version are compatible, and that the required privileges and operational impact are acceptable.

### Operational investigations

Browse the [Operational Query Collection](SIEM/README.md#operational-query-collection) and select the intended platform, query type and use case. Read the query header, verify the approved tenant/workspace, data availability, input values, time range and validation status, and run only the selected query in its intended editor. Operational queries are not invoked by configuration collectors. Do not commit populated parameters or results.

### Getting the repository

```sh
git clone https://github.com/mabaer/technical-security-review.git
cd technical-security-review
```

There is no universal entry point or shared runtime. Execution requirements depend on the platform and the selected script.

### Platform collection overview

- **Windows:** [Windows README](Windows/README.md) — individual PowerShell checks, domain scripts and `Windows/collect-all.ps1`.
- **SQL Server:** [MSSQL README](MSSQL/README.md) — standalone T-SQL, domain scripts, `MSSQL/collect-all.sql` and an optional PowerShell wrapper. Select the authorized instance and database scope explicitly.
- **Linux:** [Linux README](Linux/README.md) — standalone commands, Bash domain scripts and `Linux/collect-all.sh`. Opt-in checks require explicit check-ID selection.

- **MySQL / MariaDB:** [MySQL README](MySQL/README.md) — shared and engine-specific SQL, two native collectors and an optional PowerShell wrapper. Select the authorized engine and scope explicitly.

- **PostgreSQL:** [PostgreSQL README](PostgreSQL/README.md) — standalone SQL, domain scripts, a generated psql collector and an optional PowerShell wrapper. Select the authorized database and scope explicitly.

- **SAP AS ABAP:** [SAP AS ABAP README](SAP/ABAP/README.md) — manual display procedures and existing owner evidence; no automated collector. Select the authorized system, client, instance and other evidence scopes explicitly.

- **SAP HANA:** [SAP HANA README](SAP/HANA/README.md) — standalone SQL, domain scripts and optional `SAP/HANA/collect-all.py` using the SAP HANA Python client. Select one authorized database; opt-in checks require explicit check-ID and scope approval.

- **Active Directory:** [Active Directory README](Identity/Active-Directory/README.md) — native RSAT PowerShell domain scripts and optional `Identity/Active-Directory/collect-all.ps1`. Select one approved DC and expected domain; forest checks require explicit IDs and separate approval.

- **Microsoft Entra ID:** [Microsoft Entra ID README](Identity/Microsoft-Entra-ID/README.md) — Microsoft Graph v1.0 domain scripts and optional `Identity/Microsoft-Entra-ID/collect-all.ps1`. Use an existing authorized process-scoped session and one expected tenant GUID; opt-in checks require explicit IDs.

- **Microsoft 365:** [Microsoft 365 README](Cloud/Microsoft-365/README.md) — workload-specific manual reviews, Exchange Online domain scripts and optional `Cloud/Microsoft-365/collect-all.ps1`. Use an existing authorized Exchange Online REST session and expected tenant GUID; opt-in checks require explicit IDs.

- **Microsoft Azure:** [Azure README](Cloud/Azure/README.md) — subscription-scoped ARM and Resource Graph queries through Az.Accounts, domain scripts and optional `Cloud/Azure/collect-all.ps1`. Use an existing authorized commercial-cloud context and expected tenant and subscription GUIDs; opt-in checks require explicit IDs.

- **AWS:** [AWS README](Cloud/AWS/README.md) — AWS CLI v2 domain scripts and optional `Cloud/AWS/collect-all.py` using Python. Use caller-established temporary environment credentials, one approved account and region, and an exact non-root principal ARN; opt-in checks require explicit IDs.

- **Microsoft Sentinel:** [Sentinel README](SIEM/Microsoft-Sentinel/README.md) — workspace-scoped ARM configuration checks, domain scripts and optional `SIEM/Microsoft-Sentinel/collect-all.ps1`. Use an existing authorized AzureCloud context, expected tenant and subscription GUIDs and full workspace ARM resource ID; opt-ins require explicit IDs. Operational queries are separate.

Versioned platform packages may be distributed via [GitHub Releases](https://github.com/mabaer/technical-security-review/releases). Review validation status before use; pre-release packages may be untested. The repository itself can be downloaded as a ZIP from GitHub.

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

Distributed under the [MIT License](LICENSE), including its warranty and liability provisions.
