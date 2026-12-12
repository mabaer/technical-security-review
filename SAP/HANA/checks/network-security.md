# Network Security

[Opt-in SQL script](../scripts/network-security.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-NET-001 — SQL Service Port Inventory

Retrieve reported internal and SQL ports for visible services.

```sql
SELECT
    'SAPHANA-NET-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "HOST" AS "HostName",
    "SERVICE_NAME" AS "ServiceName",
    "PORT" AS "ServicePort",
    "SQL_PORT" AS "SqlPort",
    "ACTIVE_STATUS" AS "ActiveStatus"
FROM "SYS"."M_SERVICES"
ORDER BY "HOST", "SERVICE_NAME", "PORT";
```

**Notes:** Database / Host scope. Opt-in. Requires approval for every visible host and port; request filtered evidence if the scope is narrower. Ports are service metadata, not proof of socket binding or reachability; zero or NULL may indicate no applicable SQL port.

**References:** [M_SERVICES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20c4ef8375191014bd51ad2f0677db6a.html), [Communication channels](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbbe3e28bb571014ad62c73d8bac100b.html?locale=en-us)

## SAPHANA-NET-002 — Internal Network Interface Configuration

Retrieve stored internal communication interface mode.

```sql
SELECT
    'SAPHANA-NET-002' AS "CheckId",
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
  AND LOWER("SECTION") = 'communication'
  AND LOWER("KEY") IN ('listeninterface')
  AND EXISTS (SELECT 1 FROM "SYS"."M_DATABASE" WHERE "DATABASE_NAME" = 'SYSTEMDB')
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
```

**Notes:** System / SystemDB / Host scope. Opt-in. Requires explicit approval for every visible configuration layer and host; otherwise use filtered owner evidence. Resolve applicable defaults, overrides and effective service values using CFG-006/007; absent rows are inconclusive. Run only from SYSTEMDB with system-wide and host approval. Identity predicate is defense in depth, not a scope guarantee. Interpret .local/.internal/.global according to the installed topology; no interface changes.

**References:** [Internal network configuration](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/3fd4912896284029931997903c75d956.html), [Network configuration recommendations](https://help.sap.com/docs/PRODUCT_ID/742945a940f240f4a2a0e39f93d3e2d4/eccef06eabe545e68d5019bcb6d8e342.html?locale=en-US&state=PRODUCTION&version=Latest), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07)

## SAPHANA-NET-003 — Visible Remote Connection Encryption Summary

Summarize visible remote connection rows by encryption flag without returning identities.

```sql
SELECT
    'SAPHANA-NET-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "IS_ENCRYPTED",
    COUNT(*) AS "VisibleRemoteConnectionCount"
FROM "SYS"."M_CONNECTIONS"
WHERE "CONNECTION_TYPE" = 'Remote'
  AND "END_TIME" IS NULL
GROUP BY "IS_ENCRYPTED"
ORDER BY "IS_ENCRYPTED";
```

**Notes:** Database scope. Opt-in. Requires approval for aggregate monitoring of other sessions. END_TIME excludes closed history rows; verify installed revision semantics and visibility. Point-in-time observations are not proof of enforced policy or a count of all network traffic. No session termination.

**References:** [M_CONNECTIONS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20abcf1f75191014a254a82b3d0f66bf.html), [Secure JDBC/ODBC communication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbd3d887bb571014bf05ca887f897b99.html?locale=en-US&source=redirect)

## SAPHANA-NET-004 — Actual Listener and Interface Evidence

Correlate configured services with existing host listener evidence.

```text
Request an existing sanitized socket/listener inventory for approved hosts,
including local bind scope, port, owning HANA service and intended network
zone. Compare with SYS-004, NET-001 and NET-002. Identify unexpected wildcard
bindings or additional administrative/HTTP endpoints. Do not scan or probe
ports, run new host commands, or inspect process command lines.
```

**Notes:** Host / System scope. Manual-only. Host owner evidence only; a wildcard bind does not establish external reachability. Dedicated XS security is outside this review.

**References:** [M_SERVICES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20c4ef8375191014bd51ad2f0677db6a.html), [Communication channels](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbbe3e28bb571014ad62c73d8bac100b.html?locale=en-us), [Internal network configuration](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/3fd4912896284029931997903c75d956.html)

## SAPHANA-NET-005 — Client Network Segmentation Evidence

Review approved client-to-database paths and network policy.

```text
Request existing network diagrams and sanitized firewall/ACL evidence for
approved SQL client, application and management zones. Compare allowed
sources, destination roles/ports and policy exceptions against NET-001/004.
Record review dates and ownership. Do not test connectivity, scan endpoints
or access unrelated network devices.
```

**Notes:** Landscape / Host scope. Manual-only. Firewall configuration is not proof of observed reachability; user group connection restrictions are covered by ACL-006.

**References:** [Network configuration recommendations](https://help.sap.com/docs/PRODUCT_ID/742945a940f240f4a2a0e39f93d3e2d4/eccef06eabe545e68d5019bcb6d8e342.html?locale=en-US&state=PRODUCTION&version=Latest), [Communication channels](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbbe3e28bb571014ad62c73d8bac100b.html?locale=en-us)

## SAPHANA-NET-006 — Internal Network Segmentation Evidence

Review service-to-service network isolation and permitted paths.

```text
Request existing internal network topology, interface assignment and
firewall policy evidence for approved scale-up/scale-out hosts. Compare
NET-002 with ENC-009 and confirm whether internal traffic is restricted to
intended networks. Record approved exceptions. Do not enumerate unrelated
hosts or collect raw address maps unless separately authorized.
```

**Notes:** System / Host / Landscape scope. Manual-only. Internal network segmentation and TLS are complementary; replication network policy is reviewed under INT-009.

**References:** [Network configuration recommendations](https://help.sap.com/docs/PRODUCT_ID/742945a940f240f4a2a0e39f93d3e2d4/eccef06eabe545e68d5019bcb6d8e342.html?locale=en-US&state=PRODUCTION&version=Latest), [Internal network configuration](https://help.sap.com/docs/SAP_HANA_PLATFORM/6b94445c94ae495c83a19646e7c3fd56/3fd4912896284029931997903c75d956.html), [Communication channels](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbbe3e28bb571014ad62c73d8bac100b.html?locale=en-us)

## SAPHANA-NET-007 — Administration and HTTP Endpoint Exposure Evidence

Review exposure of approved HANA-associated administration endpoints.

```text
Use approved architecture and existing listener/firewall evidence to identify
cockpit, database administration, HTTP and proxy endpoints relevant to the
review. Confirm management-only access, allowed clients, TLS termination
and ownership. Record which endpoints are external components rather than
HANA SQL services. Do not browse or test endpoint URLs.
```

**Notes:** Host / Landscape scope. Manual-only. Dedicated XS application assessments and cockpit host hardening remain separate.

**References:** [Communication channels](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/dbbe3e28bb571014ad62c73d8bac100b.html?locale=en-us), [Network configuration recommendations](https://help.sap.com/docs/PRODUCT_ID/742945a940f240f4a2a0e39f93d3e2d4/eccef06eabe545e68d5019bcb6d8e342.html?locale=en-US&state=PRODUCTION&version=Latest)

## SAPHANA-NET-008 — Network Egress and Integration Boundary Evidence

Review network restrictions on approved outbound database and agent traffic.

```text
Request existing egress policy and approved destination classes for database
hosts and separately scoped integration agents. Compare permitted paths with
INT-001/002/006 and approved replication boundaries. Record ownership and
exceptions without collecting connection strings or endpoint secrets. Do not
resolve or connect to destinations or test blocked traffic.
```

**Notes:** Landscape / Host scope. Manual-only. Remote source inventory is not proof of current outbound traffic or firewall enforcement.

**References:** [Network configuration recommendations](https://help.sap.com/docs/PRODUCT_ID/742945a940f240f4a2a0e39f93d3e2d4/eccef06eabe545e68d5019bcb6d8e342.html?locale=en-US&state=PRODUCTION&version=Latest), [SDI communication channel security](https://help.sap.com/docs/HANA_SMART_DATA_INTEGRATION/7952ef28a6914997abc01745fef1b607/761ce9c2242d40ebba2b77746d0fe805.html), [Secure inter-site communication](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/9a2f4243a9ad48ae9fe77c65e51c276f.html?locale=en-us)
