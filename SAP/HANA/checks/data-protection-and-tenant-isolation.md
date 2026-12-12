# Data Protection and Tenant Isolation

[Opt-in SQL script](../scripts/data-protection-and-tenant-isolation.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-DAT-001 — Tenant OS Isolation Configuration

Inspect stored tenant OS isolation configuration from the approved SYSTEMDB.

```sql
SELECT
    'SAPHANA-DAT-001' AS "CheckId",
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
  AND LOWER("SECTION") = 'multidb'
  AND LOWER("KEY") = 'database_isolation'
ORDER BY "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System scope. Opt-in. SYSTEMDB only, with separate system-wide scope and approval for all visible hosts/layers. Check installed effective value via CFG-007. High isolation involves OS-level separation; it is not proof of correct filesystem permissions or encryption.

**References:** [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Database isolation](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/d84c28a3cf324e59aa17f301b13497a9.html), [Increase the system isolation level](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/a92f66e5a6564c1bafd33244b94558dc.html)

## SAPHANA-DAT-002 — Cross-Database Access Enablement

Retrieve stored system configuration for cross-database access.

```sql
SELECT
    'SAPHANA-DAT-002' AS "CheckId",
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
  AND LOWER("SECTION") = 'cross_database_access'
  AND LOWER("KEY") = 'enabled'
ORDER BY "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System scope. Opt-in. SYSTEMDB only, separately authorized system scope. Compare with installed defaults and effective state; absence is not evidence of disabled access. Does not enumerate target relationships. No cross-database queries.

**References:** [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Enable and configure cross-database access](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/5c190a0e07d64f9dac98af993881bfc5.html?version=2.0.08)

## SAPHANA-DAT-003 — Cross-Database Target Allowlist

Retrieve stored directional cross-database target settings.

```sql
SELECT
    'SAPHANA-DAT-003' AS "CheckId",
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
  AND LOWER("SECTION") = 'cross_database_access'
  AND SUBSTRING(LOWER("KEY"), 1, 12) = 'targets_for_'
ORDER BY "LAYER_NAME", "TENANT_NAME", "HOST", "KEY";
```

**Notes:** System scope. Opt-in. SYSTEMDB only, explicit approval for all source and target tenant identifiers and visible layers. Relationships are directional; a configured target is not proof of effective access. Correlate DAT-002 and DAT-004. Do not connect to targets.

**References:** [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Enable and configure cross-database access](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/5c190a0e07d64f9dac98af993881bfc5.html?version=2.0.08), [Cross-database authorization](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/5e7cb596907541a89d67884390585eb0.html)

## SAPHANA-DAT-004 — Cross-Database Identity and Authorization Mapping

Review existing sanitized remote identity mapping and least-privilege evidence.

```text
Use DAT-002/003 where system scope is approved. For each individually approved
source/target relationship, request existing sanitized evidence of remote identity
mappings, target-side grants and approved purpose. Record direction and mapping
coverage separately. Do not enumerate remote identities beyond scope, establish
connections, issue cross-database SELECTs or test mapped credentials.
```

**Notes:** Landscape scope. Manual-only. Authorization is target-side and mapping-dependent. Configuration enablement and target allowlist alone do not establish access to a specific object.

**References:** [Enable and configure cross-database access](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/5c190a0e07d64f9dac98af993881bfc5.html?version=2.0.08), [Cross-database authorization](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/5e7cb596907541a89d67884390585eb0.html)

## SAPHANA-DAT-005 — Tenant Configuration Change Blocklist

Review critical system properties protected against tenant-level changes.

```text
Request a sanitized existing read-only display of the SYSTEMDB configuration
change blocklist (multidb.ini) and approved deviations from the installed
revision baseline. Review protection of security-sensitive system settings,
including applicable authentication, network and persistence properties.
Record missing evidence or documented exceptions; do not edit the blocklist.
```

**Notes:** System scope. Manual-only. Requires separately authorized system scope. Default blocklisted properties vary by revision; do not infer enforcement from a static baseline alone.

**References:** [Default blocklisted system properties](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/fcdfe0bdac344c2897efe3aa4719c381.html?version=2.0.08), [Recommendations for tenant database management](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/a6e033bd909948d5b12caeb2ceba20d4.html)

## SAPHANA-DAT-006 — Restricted Tenant Functionality

Review enabled and disabled tenant features.

```text
In the individually approved tenant, request an existing read-only display of
SYS.M_CUSTOMIZABLE_FUNCTIONALITIES limited to feature names and enabled status,
or sanitized owner evidence. Compare available file, network, import/export
and other resource-access features with approved workload requirements.
Do not use SYS_DATABASES or enable, invoke or test features.
```

**Notes:** Tenant scope. Manual-only. Manual-only pending exact column verification on the installed revision. SYSTEMDB-wide feature inventory requires separate approval. Feature restrictions supplement rather than replace object privileges.

**References:** [Restricted features in tenant databases](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/9d580c6463804799b9781c97ab6ebe19.html), [Recommendations for tenant database management](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/a6e033bd909948d5b12caeb2ceba20d4.html)

## SAPHANA-DAT-007 — Analytic Privilege and Row Filtering Evidence

Review existing analytic privilege coverage for approved views.

```text
Request sanitized model metadata for approved views, including whether
structured privilege checks are configured, applicable role assignments and
existing review evidence for static and dynamic filters. Compare with ACL-007
and owner-approved expected row-access policy. Do not query protected views,
execute dynamic filter procedures or retrieve filter values.
```

**Notes:** Database scope. Manual-only. EFFECTIVE_STRUCTURED_PRIVILEGES may involve dynamic filter evaluation or reveal conditions; intentionally not executed by TSR. Analytic privileges and SQL object privileges are distinct.

**References:** [Runtime authorization check of analytic privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/db925756bb5710148dc1a517b80bc3bc.html), [GRANTED_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a5958e751910149536e9ab4b54dd87.html?locale=zh-CN)

## SAPHANA-DAT-008 — Data Masking and Unmasked Access Evidence

Review masking coverage and exceptional unmasked access.

```text
Request a sanitized catalog/design extract for selected sensitive objects,
showing masking presence, applicable mask mode and approved principals with
UNMASKED rights. Compare direct grants, inherited access, ownership and
base-object access paths with policy. Review existing test evidence only;
do not retrieve data, mask expressions or execute protected views.
```

**Notes:** Database scope. Manual-only. Masking is not encryption or anonymization. Owner and definer-context rules depend on object type and mask mode. No claim of effective masking without appropriate evidence.

**References:** [Authorization in masked tables and views](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/34eec002b818424fb42e2fe1bda20fa1.html), [EFFECTIVE_PRIVILEGES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20a2f3ea75191014a4c1d9b0859b9917.html)

## SAPHANA-DAT-009 — Anonymization and Data Release Evidence

Review design and existing validation for anonymized views where used.

```text
Request sanitized owner evidence of the anonymization method, approved
privacy parameters, release audience, access to underlying objects and
existing privacy validation or risk review. Verify scope and review date.
Do not query anonymized or raw datasets or attempt re-identification.
```

**Notes:** Database scope. Manual-only. Conditional on feature use. Presence of an anonymized view is not proof of acceptable re-identification risk; privacy thresholds are owner-defined.

**References:** [Data anonymization](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/6cf9d55f4d3d45b0bcdb41756d86629f.html)

## SAPHANA-DAT-010 — Tenant Host and Filesystem Separation Evidence

Review existing operational evidence for OS-level isolation.

```text
For approved hosts and tenants, request sanitized evidence of separate OS
identities where high isolation is configured, ownership and permissions of
database-specific files, process identity separation and relevant exception
records. Correlate with DAT-001 and approved deployment topology. Do not read
files, switch OS identities or perform isolation tests.
```

**Notes:** Host scope. Manual-only. Host scope requires separate approval. Configuration alone does not establish effective filesystem permissions. Encryption and backup protection are covered in later domains.

**References:** [Database isolation](https://help.sap.com/docs/SAP_HANA_PLATFORM/b3ee5778bc2e4a089d3299b82ec762a7/d84c28a3cf324e59aa17f301b13497a9.html), [Increase the system isolation level](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/a92f66e5a6564c1bafd33244b94558dc.html)
