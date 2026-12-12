# Integration Security

[Domain SQL script](../scripts/integration-security.sql) | [Opt-in SQL script](../scripts/integration-security.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-INT-001 — Remote Source Adapter Summary

Count visible configured remote sources by adapter without returning destination names.

```sql
SELECT
    'SAPHANA-INT-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "ADAPTER_NAME" AS "AdapterName",
    COUNT(*) AS "VisibleRemoteSourceCount"
FROM "SYS"."REMOTE_SOURCES"
GROUP BY "ADAPTER_NAME"
ORDER BY "ADAPTER_NAME";
```

**Notes:** Database scope. Local catalog metadata only; does not browse remote objects, connect, or prove remote source availability. Custom adapter names can reveal integration technology.

**References:** [REMOTE_SOURCES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20ccdd3975191014af6fc087f30c56da.html), [Smart data access security](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/1bd53b25a4e6446c8285f0f5e1af727c.html?locale=de-DE&state=PRODUCTION&version=2.0.08)

## SAPHANA-INT-002 — Remote Source Inventory

Retrieve visible remote source names and adapter types from the local catalog.

```sql
SELECT
    'SAPHANA-INT-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "REMOTE_SOURCE_NAME",
    "ADAPTER_NAME"
FROM "SYS"."REMOTE_SOURCES"
ORDER BY "REMOTE_SOURCE_NAME", "ADAPTER_NAME";
```

**Notes:** Database scope. Opt-in. Requires approval for remote source identifiers; names need not be unique across schemas and may reveal external systems. Do not select connection/configuration/credential columns or use remote metadata browsing functions.

**References:** [REMOTE_SOURCES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20ccdd3975191014af6fc087f30c56da.html), [Smart data access security](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/1bd53b25a4e6446c8285f0f5e1af727c.html?locale=de-DE&state=PRODUCTION&version=2.0.08)

## SAPHANA-INT-003 — Virtual Table Inventory Summary

Count locally defined visible virtual tables without reading remote data.

```sql
SELECT
    'SAPHANA-INT-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    COUNT(*) AS "VisibleVirtualTableCount"
FROM "SYS"."VIRTUAL_TABLES";
```

**Notes:** Database scope. Catalog metadata only. Count is visibility-filtered and does not establish access to remote data or actual usage. Never query virtual tables themselves.

**References:** [VIRTUAL_TABLES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/21031a8775191014bd929f35e4263f06.html), [Smart data access security](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/1bd53b25a4e6446c8285f0f5e1af727c.html?locale=de-DE&state=PRODUCTION&version=2.0.08)

## SAPHANA-INT-004 — Remote Source Object Privilege Grants

Review direct grants of selected integration-specific object privileges.

```sql
SELECT
    'SAPHANA-INT-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "GRANTEE_SCHEMA_NAME",
    "GRANTEE",
    "GRANTEE_TYPE",
    "OBJECT_TYPE",
    "SCHEMA_NAME",
    "OBJECT_NAME",
    "PRIVILEGE",
    "IS_GRANTABLE",
    "IS_VALID"
FROM "SYS"."GRANTED_PRIVILEGES"
WHERE "PRIVILEGE" = 'CREATE VIRTUAL TABLE'
ORDER BY "OBJECT_NAME", "GRANTEE", "PRIVILEGE";
```

**Notes:** Database scope. Opt-in. Requires approval for principal and object identifiers. Selected direct grant names only; verify source object type and supported privilege spellings on the installed revision. Review CREATE REMOTE SOURCE system grants using PRV-004; compare inherited/ownership rights with PRV and additional source-specific grants with owner evidence. Does not establish remote system permissions.

**References:** [GRANTED_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a5958e751910149536e9ab4b54dd87.html?locale=zh-CN), [Smart data access security](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/1bd53b25a4e6446c8285f0f5e1af727c.html?locale=de-DE&state=PRODUCTION&version=2.0.08), [Remote source and virtual table privileges](https://help.sap.com/docs/HANA_SMART_DATA_INTEGRATION/7952ef28a6914997abc01745fef1b607/a9b579afd5ba45b3889dd69db985b7d6.html)

## SAPHANA-INT-005 — Remote Source Credential and Authorization Model

Review credential scope and authorization boundaries for approved remote sources.

```text
For individually approved sources, request existing sanitized evidence of
shared technical versus individual secondary credential mode, source owner,
remote-source and virtual-object permissions, remote-side least privilege,
credential custody and rotation. Compare with INT-002/004 and PRV/ACL.
Do not display or export credential contents, connection strings or test access.
```

**Notes:** Database / Landscape scope. Manual-only. A shared technical credential can represent a different remote identity from the local user. Remote-side rights require separate owner evidence.

**References:** [Smart data access security](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/1bd53b25a4e6446c8285f0f5e1af727c.html?locale=de-DE&state=PRODUCTION&version=2.0.08), [Secure internal credential store](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/282f9db1598d41aa81b49d871a5b0f51.html)

## SAPHANA-INT-006 — Remote Source Transport and Trust Evidence

Review transport encryption and trust verification for approved remote sources.

```text
Request existing adapter-specific settings summaries for TLS enforcement,
certificate and hostname verification, permitted destination identity and
trust maintenance for each approved source. Identify unsupported encryption
or verification exceptions. Do not open raw connection properties, browse
remote schemas, or invoke connection tests.
```

**Notes:** Database / Landscape scope. Manual-only. Adapter support and settings vary; local SQL TLS settings do not secure every outbound source.

**References:** [Smart data access security](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/1bd53b25a4e6446c8285f0f5e1af727c.html?locale=de-DE&state=PRODUCTION&version=2.0.08), [SDI SSL configuration](https://help.sap.com/docs/r/7952ef28a6914997abc01745fef1b607/2.0_SPS08/en-US/462b5562baed4f6c86406a2dd4b43d0e.html)

## SAPHANA-INT-007 — Data Provisioning Agent Security Evidence

Review approved SDI agent registration, authorization and communication paths.

```text
If SDI is deployed, obtain existing owner evidence of approved agent and
adapter inventory, registration ownership, service account restrictions,
agent-to-HANA and agent-to-source channel security, and update governance.
Record whether agent paths are local or remote. Do not initiate registration,
agent discovery, configuration export or new external connections.
```

**Notes:** Landscape / Host scope. Manual-only. Agent hosts and remote data sources are separately scoped; record not applicable only with deployment evidence.

**References:** [SDI communication channel security](https://help.sap.com/docs/HANA_SMART_DATA_INTEGRATION/7952ef28a6914997abc01745fef1b607/761ce9c2242d40ebba2b77746d0fe805.html), [SDI SSL configuration](https://help.sap.com/docs/r/7952ef28a6914997abc01745fef1b607/2.0_SPS08/en-US/462b5562baed4f6c86406a2dd4b43d0e.html)

## SAPHANA-INT-008 — System Replication Topology and Access Evidence

Review existing system replication mode and approved secondary access.

```text
From the approved system owner obtain a sanitized existing replication
status summary (for example the cockpit System Replication view): topology,
replication/operation modes, status, approved secondary read access and
administration boundaries. Review any secondary audit routing and exceptions.
Do not connect to secondary sites, refresh remote monitoring or run takeover.
```

**Notes:** System / Landscape scope. Manual-only. System replication is not a backup or proof of recovery readiness. Distinguish local evidence from remote-site assertions.

**References:** [System replication tile](https://help.sap.com/docs/SAP_HANA_PLATFORM/4e9b18c116aa42fc84c7dbfd02111aba/5b03b91c612b44b7a4730fb074c06938.html?locale=en-US&state=PRODUCTION&version=2.0.07), [Secure inter-site communication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/9a2f4243a9ad48ae9fe77c65e51c276f.html?locale=en-us), [Audit trails](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/db560e7bbb57101490d4a1364440077f.html)

## SAPHANA-INT-009 — System Replication TLS and Network Configuration

Retrieve stored replication channel encryption and interface settings.

```sql
SELECT
    'SAPHANA-INT-009' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini')
  AND LOWER("SECTION") = 'system_replication_communication'
  AND LOWER("KEY") IN ('enable_ssl', 'listeninterface')
  AND EXISTS (SELECT 1 FROM "SYS"."M_DATABASE" WHERE "DATABASE_NAME" = 'SYSTEMDB')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
```

**Notes:** System / SystemDB / Landscape scope. Opt-in. Requires explicit approval for every visible configuration layer and host; otherwise use filtered owner evidence. Resolve applicable defaults, overrides and effective service values using CFG-006/007; absent rows are inconclusive. Run only in approved SYSTEMDB with system-wide and replication metadata approval. Identity predicate is defense in depth. From SPS 07 secure communication defaults changed; verify installed revision and existing owner evidence for each approved site and channel. No partner connections or TLS tests.

**References:** [Secure inter-site communication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/9a2f4243a9ad48ae9fe77c65e51c276f.html?locale=en-us), [Replication TLS configuration](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/ec50b815f5b740d7a9777d80f7104a2c?html=US), [Network configuration recommendations](https://help.sap.com/docs/PRODUCT_ID/742945a940f240f4a2a0e39f93d3e2d4/eccef06eabe545e68d5019bcb6d8e342.html?locale=en-US&state=PRODUCTION&version=Latest), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07)
