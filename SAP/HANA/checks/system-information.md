# System Information

[Domain SQL script](../scripts/system-information.sql) | [Opt-in SQL script](../scripts/system-information.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-SYS-001 — Database Identity and Version

Retrieve the connected database identity and reported HANA revision.

```sql
SELECT
    'SAPHANA-SYS-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SYSTEM_ID" AS "SystemId",
    "DATABASE_NAME" AS "DatabaseName",
    "VERSION" AS "DatabaseVersion",
    "USAGE" AS "UsageType"
FROM "SYS"."M_DATABASE";
```

**Notes:** Database scope. Run first and compare SID and database with the approved target. USAGE is a declared operational classification, not a verified production boundary. Version is not evidence of patch compliance. The platform identity fields are corroborated by SAP administration documentation; native column compatibility remains pending.

**References:** [Database identity](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/5cb9e264dcc94a87931bf8b8daf0ba7c.html), [System and statistics views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/be769578bb571014bc0cecef4b461dbb.html), [SAP HANA Platform SQL reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/108da979c1e641cbb14ff108b7f01509.html?version=2.0.08)

## SAPHANA-SYS-002 — Current Execution Context

Identify the current session, user and schema without querying other sessions.

```sql
SELECT
    'SAPHANA-SYS-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    CURRENT_USER AS "CurrentUser",
    SESSION_USER AS "SessionUser",
    CURRENT_SCHEMA AS "CurrentSchema",
    CURRENT_CONNECTION AS "ConnectionId"
FROM "SYS"."DUMMY";
```

**Notes:** Connection scope. Run as standalone SQL, not inside a definer-context routine. Current user and session user can differ by execution context; neither establishes effective privileges. Names and connection identifiers are sensitive.

**References:** [CURRENT_CONNECTION](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20dde16475191014bf3090e6b2e9857f.html), [SAP HANA Platform SQL reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/108da979c1e641cbb14ff108b7f01509.html?version=2.0.08)

## SAPHANA-SYS-003 — Database Startup Metadata

Retrieve reported startup time for the connected database.

```sql
SELECT
    'SAPHANA-SYS-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "DATABASE_NAME" AS "DatabaseName",
    "START_TIME" AS "DatabaseStartTime"
FROM "SYS"."M_DATABASE";
```

**Notes:** Database scope. Preserve the native timestamp without assuming UTC; confirm its time basis against installed documentation and owner evidence before converting. This is not a host boot time or availability guarantee.

**References:** [System and statistics views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/be769578bb571014bc0cecef4b461dbb.html), [SAP HANA Platform SQL reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/108da979c1e641cbb14ff108b7f01509.html?version=2.0.08)

## SAPHANA-SYS-004 — Database Service Inventory

Retrieve visible service names and state for the connected database.

```sql
SELECT
    'SAPHANA-SYS-004' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "SERVICE_NAME" AS "ServiceName",
    "ACTIVE_STATUS" AS "ActiveStatus",
    COUNT(*) AS "ServiceCount"
FROM "SYS"."M_SERVICES"
GROUP BY "SERVICE_NAME", "ACTIVE_STATUS"
ORDER BY "SERVICE_NAME", "ACTIVE_STATUS";
```

**Notes:** Database scope. Aggregated to avoid unnecessary host and port disclosure. Service visibility depends on the connected database and granted privileges. An active service is not proof of network reachability or secure configuration.

**References:** [M_SERVICES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20c4ef8375191014bd51ad2f0677db6a.html), [System and statistics views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/be769578bb571014bc0cecef4b461dbb.html)

## SAPHANA-SYS-005 — System Database Inventory

List visible database names, active state and startup policy from SYSTEMDB.

```sql
SELECT
    'SAPHANA-SYS-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "DATABASE_NAME" AS "DatabaseName",
    "ACTIVE_STATUS" AS "ActiveStatus",
    "RESTART_MODE" AS "RestartMode"
FROM "SYS"."M_DATABASES"
WHERE EXISTS (SELECT 1 FROM "SYS"."M_DATABASE" WHERE "DATABASE_NAME" = 'SYSTEMDB')
ORDER BY "DATABASE_NAME";
```

**Notes:** System / SystemDB scope. Opt-in. Run only in an explicitly authorized SYSTEMDB session with system-wide inventory approval. The predicate is defense in depth, not a scope guarantee; a wrong database can still produce a missing-view error. No tenant connections or startup actions. Stopped tenants may be intentional.

**References:** [Tenant database inventory](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/2ec5038d9c5448d9a769284a76cce3dc.html?version=2.0.08), [Tenant startup policy](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/712252a0a3f048a2a621c00e8fe0341c.html), [System and statistics views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/be769578bb571014bc0cecef4b461dbb.html)

## SAPHANA-SYS-006 — Host Build and Instance Inventory

Collect limited host-specific HANA build and instance identifiers.

```sql
SELECT
    'SAPHANA-SYS-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "HOST" AS "HostName",
    "KEY" AS "PropertyName",
    "VALUE" AS "PropertyValue"
FROM "SYS"."M_HOST_INFORMATION"
WHERE "KEY" IN ('build_version', 'build_branch', 'sapsystem', 'sid')
ORDER BY "HOST", "KEY";
```

**Notes:** Host / System scope. Opt-in. Requires authorization for all hosts visible to the connection; use SYSTEMDB with system-wide approval, or request filtered owner evidence for narrower scope. SAP documents the selected keys without an INIFILE ADMIN requirement; general catalog filtering still applies. No OS usernames, paths, or IP addresses. A host build row does not establish the running version of every service.

**References:** [M_HOST_INFORMATION](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b10028751910148c1c9de602d771de.html), [System and statistics views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/be769578bb571014bc0cecef4b461dbb.html)

## SAPHANA-SYS-007 — Deployment and Landscape Context

Record the operational boundaries and owner-approved topology.

```text
Use existing approved architecture and inventory records.
Record SID, connected database role (SYSTEMDB or tenant), declared environment,
scale-up/scale-out design, approved hosts and whether replication or managed
infrastructure is present. Mark unapproved databases/hosts as excluded.
Reconcile with SYS-001, SYS-004 and authorized SYS-005/006 evidence.
Do not discover or connect to replication partners or other databases.
```

**Notes:** System / Host / Landscape scope. Manual-only. Use sanitized existing evidence; separate declared roles from observed state. Host OS and platform hardening remain separate assessments; replication security follows Integration Security.

**References:** [System and statistics views](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/be769578bb571014bc0cecef4b461dbb.html), [Tenant database inventory](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/2ec5038d9c5448d9a769284a76cce3dc.html?version=2.0.08)
