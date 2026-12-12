# Backup and Recovery

[Domain SQL script](../scripts/backup-and-recovery.sql) | [Opt-in SQL script](../scripts/backup-and-recovery.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-BAK-001 — Log Backup Interval Configuration

Retrieve the reported log backup interval and scheduling mode for the connected database.

```sql
SELECT
    'SAPHANA-BAK-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "LOG_BACKUP_TIMEOUT" AS "LogBackupTimeoutSeconds",
    "LOG_BACKUP_INTERVAL_MODE" AS "LogBackupIntervalMode"
FROM "SYS"."M_BACKUP_CONFIGURATION";
```

**Notes:** Database scope. Compare with the approved recovery point objective (RPO) and BAK-003. The timeout is not the measured age of the last usable log backup; mode and log activity affect scheduling. No backup is started.

**References:** [M_BACKUP_CONFIGURATION](https://help.sap.com/viewer/4fe29514fd584807ac9f2a04f6754767/LATEST/en-US/20a8891d7519101492c2bcf835d1c119.html), [Log backup interval mode](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/e9139f0c5c4145ba8b70d0944b6ec6aa.html), [Configuring log backups](https://learning.sap.com/courses/installing-and-administering-sap-hana/configuring-log-backups_a74edf3d-5fb1-49cd-bf56-821d607f8dff)

## SAPHANA-BAK-002 — Customer-Specific Configuration Backup Setting

Retrieve whether inclusion of customer-specific configuration in data backups is reported as enabled.

```sql
SELECT
    'SAPHANA-BAK-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "INCLUDE_CONFIGURATION_BACKUP" AS "IncludeConfigurationBackup"
FROM "SYS"."M_BACKUP_CONFIGURATION";
```

**Notes:** Database scope. This flag does not show the contents or completeness of a particular backup. Review configuration and dependent component recovery evidence in BAK-011. Never export configuration backup contents.

**References:** [M_BACKUP_CONFIGURATION](https://help.sap.com/viewer/4fe29514fd584807ac9f2a04f6754767/LATEST/en-US/20a8891d7519101492c2bcf835d1c119.html), [Customer-specific configuration backups](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/c39a9abbbb57101496d4fade60e43503.html)

## SAPHANA-BAK-003 — Log Mode and Automatic Log Backup Configuration

Retrieve stored settings controlling redo log handling and automatic log backups.

```sql
SELECT
    'SAPHANA-BAK-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" = 'global.ini'
  AND LOWER("SECTION") = 'persistence'
  AND LOWER("KEY") IN ('log_mode', 'enable_auto_log_backup')
ORDER BY "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
```

**Notes:** System / Database scope. Opt-in. Requires explicit approval for every visible layer and host; otherwise use filtered owner evidence. Resolve defaults and overrides with CFG-006/007. Normal log mode and automatic log backups support point-in-time recovery; overwrite mode does not provide equivalent recovery coverage. No row or a stored setting alone is not proof of effective policy.

**References:** [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Configuring log backups](https://learning.sap.com/courses/installing-and-administering-sap-hana/configuring-log-backups_a74edf3d-5fb1-49cd-bf56-821d607f8dff), [Backup configuration settings](https://help.sap.com/docs/r/afa922439b204e9caf22c78b6b69e4f2/2.7.0.0/en-US/b495da9a043a499893abc50c5cd367d9.html)

## SAPHANA-BAK-004 — Recent Backup Catalog Status Summary

Summarize visible backup catalog entries started within the last seven days, grouped by entry type and state.

```sql
SELECT
    'SAPHANA-BAK-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "ENTRY_TYPE_NAME" AS "EntryType",
    "STATE_NAME" AS "StateName",
    COUNT(*) AS "EntryCount",
    MAX("UTC_START_TIME") AS "LatestStartUtc",
    MAX("UTC_END_TIME") AS "LatestEndUtc"
FROM "SYS"."M_BACKUP_CATALOG"
WHERE "UTC_START_TIME" >= ADD_DAYS(CURRENT_UTCTIMESTAMP, -7)
  AND "UTC_START_TIME" <= CURRENT_UTCTIMESTAMP
GROUP BY "ENTRY_TYPE_NAME", "STATE_NAME"
ORDER BY "ENTRY_TYPE_NAME", "STATE_NAME";
```

**Notes:** Database scope. Opt-in. Approve catalog query cost with the owner before running; even a filtered aggregate may be expensive on a large catalog. Skip if load is a concern and obtain an existing summary instead. Seven days is a collection window, not a required backup frequency; older full backups can be valid. Counts are catalog entries, not files or independently verified copies. Max start and end may represent different entries. No paths, comments, messages, backup IDs or encryption hashes. Catalog success is not restore evidence; imported/copied catalog history may represent a different source database. Ask the owner to confirm provenance and current database coverage.

**References:** [Backup catalog monitoring views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/c49194e3bb5710149e40f7c738a46bf2.html), [Backup catalog information](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/0539f806e48444e882cd673e66ec37c2.html), [SAP KBA 2785814: large backup catalog overhead](https://userapps.support.sap.com/sap/support/knowledge/en/2785814)

## SAPHANA-BAK-005 — Reported Backup History Interruptions

Retrieve recent reported interruptions in backup history without collecting diagnostic messages.

```sql
SELECT
    'SAPHANA-BAK-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "UTC_TIME" AS "DetectedAtUtc"
FROM "SYS"."M_BACKUP_HISTORY_BROKEN"
WHERE "UTC_TIME" >= ADD_DAYS(CURRENT_UTCTIMESTAMP, -30)
  AND "UTC_TIME" <= CURRENT_UTCTIMESTAMP
ORDER BY "UTC_TIME" DESC
LIMIT 100;
```

**Notes:** Database scope. Opt-in. Thirty-day observation window, capped at 100 rows; not a full history or proof of recovery continuity. Empty results require visibility and view applicability confirmation. Compare existing recovery-chain evidence in BAK-012; obtain sanitized owner explanation if needed. No diagnostics, checks against backup media, or recovery operations.

**References:** [M_BACKUP_HISTORY_BROKEN](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/2726f4d07068416c8761b4da9cabfcf3.html), [Backup and recovery strategy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/ef085cd5949c40b788bba8fd3c65743e.html)

## SAPHANA-BAK-006 — Scheduled Backup Coverage and Recovery Objectives

Review existing backup scheduling and monitoring against approved recovery objectives.

```text
Request existing backup policy and scheduler status for the connected
approved database. Record full/data snapshot, delta and log backup coverage,
frequency, last expected and observed successes, unresolved failures, RPO/RTO
and assigned owners. Confirm that SYSTEMDB and each separately approved tenant
have their own applicable coverage. Compare with BAK-001/003/004.
Do not enumerate unapproved tenants or start or reschedule backups.
```

**Notes:** Database / System scope. Manual-only. A schedule is not evidence that a job ran. Obtain an existing summary for a longer approved time window if BAK-004 is insufficient. Snapshot-based plans need evidence of independently stored snapshots and applicable log recovery.

**References:** [Backup and recovery strategy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/ef085cd5949c40b788bba8fd3c65743e.html), [Backup catalog monitoring views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/c49194e3bb5710149e40f7c738a46bf2.html)

## SAPHANA-BAK-007 — Backup Catalog Protection and Retention

Review existing backup catalog backup, retention and housekeeping evidence.

```text
Use existing sanitized backup configuration and housekeeping reports.
Record catalog backup destination type (file or Backint), catalog backup
availability, retention schedule and status, retained generations, exceptions
and whether cleanup removes catalog entries only or physical copies as well.
Verify that required generations and their dependent log/delta backups remain
covered. Do not edit retention, delete entries or browse backup storage.
```

**Notes:** Database scope. Manual-only. A retained full backup alone may lack the subsequent backups needed for a point-in-time recovery. Catalog retention and physical media retention are separate. A backed-up catalog is not proof that log backups exist.

**References:** [Backup catalog backup settings](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/15d6830fe9fa42fabc16c1fb1fe285a3.html), [Backup catalog information](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/0539f806e48444e882cd673e66ec37c2.html), [Backup generation housekeeping](https://help.sap.com/docs/PRODUCT_ID/afa922439b204e9caf22c78b6b69e4f2/7c8ceb2924414f58b522aacebab55001.html?version=2.14.0.0), [Backup configuration settings](https://help.sap.com/docs/r/afa922439b204e9caf22c78b6b69e4f2/2.7.0.0/en-US/b495da9a043a499893abc50c5cd367d9.html)

## SAPHANA-BAK-008 — Backup Storage Isolation and Access Protection

Review protection of backup destinations against unauthorized access or destructive changes.

```text
Request existing storage architecture, access review and retention evidence
for approved backup destinations. Record separation from database hosts,
independent administration, least privilege, protected copies, immutability
or equivalent deletion safeguards, and monitoring of failed backup writes.
Include snapshot replicas and external media when applicable.
Do not list directories, mount media, connect to storage or retrieve files.
```

**Notes:** Database / Host / Landscape scope. Manual-only. External storage and host scope require separate approval. Record control status and exceptions, not paths, storage identifiers or access tokens. Availability of a protected copy must be supported independently.

**References:** [Backup and recovery strategy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/ef085cd5949c40b788bba8fd3c65743e.html), [SAP HANA Security Guide](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/c3d9889e3c9843bdb834e9eb56f1b041.html)

## SAPHANA-BAK-009 — Backint Integration and Credential Custody Evidence

Review backup agent trust boundaries and existing operational evidence when Backint is used.

```text
Request existing approved Backint integration records for data, log and
catalog backups. Record vendor/component version, service identity category,
configuration file permission review, credential custody, transport protection,
monitoring and evidence that the required media remain accessible for recovery.
Do not read parameter files, launch the agent, query its remote catalog or
retrieve credentials. Record not_applicable when no Backint usage is confirmed.
```

**Notes:** Database / Host / Landscape scope. Manual-only. External provider controls and support status require separately approved evidence. Backup catalog configuration can differ from data or log backup configuration. Correlate with PAT-004 and BAK-012.

**References:** [Backup catalog backup settings](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/15d6830fe9fa42fabc16c1fb1fe285a3.html), [Backup and recovery strategy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/ef085cd5949c40b788bba8fd3c65743e.html), [SAP HANA Security Guide](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/c3d9889e3c9843bdb834e9eb56f1b041.html)

## SAPHANA-BAK-010 — Backup Administration and Recovery Authority

Review separation of backup viewing, creation, deletion and recovery authority.

```text
Review existing PRV-004/007/009 evidence and owner-approved backup role
assignments. Identify holders of BACKUP ADMIN, BACKUP OPERATOR and DATABASE
ADMIN where applicable to the installed revision, and separately review host
and external backup operator authority. Record approved purpose, delegation,
separation of duties, emergency access and review dates. Do not assume roles,
grant privileges, test backup operations or retrieve additional identities.
```

**Notes:** Database / System / Host scope. Manual-only. Validate privilege names and actual operation requirements against installed documentation. Direct grants alone do not establish effective authorization. SYSTEMDB authority and tenant-local authority differ.

**References:** [Backup and recovery authorizations](https://help.sap.com/docs/SAP_HANA_PLATFORM/f157e7b47b2a417a99eadd4b6c433b77/ed040673421743d48be4cec87ea9c5b9.html), [SAP HANA Security Guide](https://help.sap.com/docs/PRODUCT_ID/b3ee5778bc2e4a089d3299b82ec762a7/c3d9889e3c9843bdb834e9eb56f1b041.html)

## SAPHANA-BAK-011 — Backup Encryption and Non-Database Recovery Dependencies

Correlate backup protection with the independent dependencies required to restore the service.

```text
Review ENC-001/005/006/007 and BAK-002. Request existing evidence for
historical backup encryption, protected root-key recovery material, required
configuration, certificates, external backup dependencies and other approved
service restoration prerequisites. Record dependency coverage and exceptions
without collecting files, credentials, key material or configuration contents.
```

**Notes:** Database / System / Host scope. Manual-only. Current encryption or configuration-inclusion flags do not establish historical backup coverage or successful key recovery. HANA database backups alone are not a complete landscape backup.

**References:** [Server-side data encryption](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/b30fda1483b34628802a8d62bd5d39df.html), [Customer-specific configuration backups](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/c39a9abbbb57101496d4fade60e43503.html), [Backup and recovery strategy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/ef085cd5949c40b788bba8fd3c65743e.html)

## SAPHANA-BAK-012 — Existing Recoverability and Restore Test Evidence

Review existing evidence of usable recovery chains and restoration outcomes.

```text
Request existing approved integrity-check, recoverability-check and restore
test reports for the relevant database and backup generations. Record test
date, scope, recovery point, measured recovery time, outcome, log-chain
coverage and outstanding issues. Correlate with BAK-004/005/006/007/011.
Do not run hdbrecovercheck, hdbbackupdiag, hdbbackupcheck, restore, recovery,
failover or media access operations as part of this review.
```

**Notes:** Database / System / Landscape scope. Manual-only. Existing checks may cover only a particular backup or recovery point. A successful integrity or catalog check is not equivalent to a completed restore. No new behavioral tests are included.

**References:** [Recoverability checking](https://help.sap.com/docs/SAP_HANA_PLATFORM/%206b94445c94ae495c83a19646e7c3fd56/c40ec3d777fd4c12a82b1b458ff2def2.html), [Backup and recovery strategy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/ef085cd5949c40b788bba8fd3c65743e.html), [Backup catalog monitoring views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/c49194e3bb5710149e40f7c738a46bf2.html)
