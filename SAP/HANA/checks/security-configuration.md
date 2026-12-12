# Security Configuration

[Domain SQL script](../scripts/security-configuration.sql) | [Opt-in SQL script](../scripts/security-configuration.opt-in.sql)

**Scope and prerequisites:** Draft targets SAP HANA 2.0 SPS 07–08 (on-premises or equivalently privately managed); native syntax and runtime validation pending. Use an existing authorized connection in a dedicated trusted SQL client session, outside an existing application transaction. Verify the approved SID and database using SAPHANA-SYS-001 before other checks; if identity is unavailable or differs, stop. A Database scope check means the connected SYSTEMDB or the individually approved tenant only; System scope requires separate system-wide authorization and SYSTEMDB where specified. Connection scope refers to this session. Host scope requires approval for the relevant hosts. Do not reconnect, switch databases, change session settings, grant privileges or expand the scope automatically. Use only approved read privileges. Catalog and monitoring views may filter data; empty rows, NULLs and errors are not evidence of security. Do not grant CATALOG READ, DATABASE ADMIN or INIFILE ADMIN merely to collect evidence. Record repository revision, approved target, check ID, UTC time and collection status separately, including for errors and empty results. Keep outputs outside the repository; minimize user, host and database identifiers. No application data, credentials, hashes, tokens or private keys. Normal query resource use and logging may occur. Retain native errors; run independently if the client stops on error. Default scripts contain only default checks; run opt-in statements individually from the separately named opt-in script after explicit approval. Manual-only checks are not scripted. For optional single-database collection, see the [platform README](../README.md); individual check prerequisites still apply.

## SAPHANA-CFG-001 — Current Transaction Isolation Level

Retrieve transaction isolation for the current standalone SQL session.

```sql
SELECT
    'SAPHANA-CFG-001' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    CURRENT_TRANSACTION_ISOLATION_LEVEL AS "TransactionIsolationLevel"
FROM "SYS"."DUMMY";
```

**Notes:** Connection scope. Session evidence, not a database-wide default or application transaction guarantee. No isolation-level changes or concurrency tests.

**References:** [CURRENT_TRANSACTION_ISOLATION_LEVEL](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/d22ded87d2951014bce8cab9a11d55a2.html)

## SAPHANA-CFG-002 — Idle Connection Timeout Configuration

Retrieve the saved idle-connection timeout entries for the named session parameter.

```sql
SELECT
    'SAPHANA-CFG-002' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini', 'indexserver.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'session'
  AND LOWER("KEY") = 'idle_connection_timeout'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System / Database scope. Opt-in. Inspect all returned layers only with explicit authorization for their full visibility; otherwise use owner evidence. The indexserver session parameter controls idle connections; other file rows are candidates whose applicability must be verified. Preserve units using installed parameter documentation; a zero may disable this mechanism. Client pools, workload behavior and active service values require separate evidence.

**References:** [Configuration parameter reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/009e68bc5f3c440cb31823a3ec4bb95b/f1b759affa5f444992736273afb7d9fe.html), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Database-specific configuration parameters](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/4e763ae2b4eb415f956da2d22c1b45d9.html?version=2.0.07)

## SAPHANA-CFG-003 — Statement Timeout Configuration

Retrieve stored statement timeout entries in the selected session configuration files.

```sql
SELECT
    'SAPHANA-CFG-003' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('global.ini', 'indexserver.ini', 'nameserver.ini')
  AND LOWER("SECTION") = 'session'
  AND LOWER("KEY") = 'statement_timeout'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System / Database scope. Opt-in. Inspect all visible layers only with explicit scope approval. Stored values are not necessarily effective for each session or statement. Workload classes and session overrides may affect enforcement; verify units and precedence on the installed revision. Do not run a long statement as a test.

**References:** [Configuration parameter reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/009e68bc5f3c440cb31823a3ec4bb95b/f1b759affa5f444992736273afb7d9fe.html), [Workload management](https://learning.sap.com/courses/using-monitoring-and-performance-tools-in-sap-hana/setting-up-sap-hana-workload-management_a9071839-b893-4c60-9551-eaecf50bbed0), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07)

## SAPHANA-CFG-004 — Secure CLIENT Parameter Policy

Review the configuration that restricts changes to the application CLIENT parameter.

```sql
SELECT
    'SAPHANA-CFG-004' AS "CheckId",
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
  AND LOWER("SECTION") = 'authorization'
  AND LOWER("KEY") = 'secure_client_parameter'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System / Database scope. Opt-in. Requires approval for all visible layers. CLIENT is application context, not HANA tenant identity. Assess the intended named-user versus technical-user model and the corresponding privileges separately. No CLIENT changes or authorization tests. SAP guidance identifies true as the restrictive setting; verify effective value using CFG-006.

**References:** [Recommendations for database users, roles and privileges](https://help.sap.com/docs/SAP_HANA_PLATFORM/742945a940f240f4a2a0e39f93d3e2d4/45955420940c4e80a1379bc7270cead6.html), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07), [Database-specific configuration parameters](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/4e763ae2b4eb415f956da2d22c1b45d9.html?version=2.0.07)

## SAPHANA-CFG-005 — Internal Support Role Grant Limit

Retrieve configured limits for simultaneous internal support role assignments.

```sql
SELECT
    'SAPHANA-CFG-005' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "FILE_NAME" AS "FileName",
    "LAYER_NAME" AS "LayerName",
    "TENANT_NAME" AS "LayerDatabase",
    "HOST" AS "LayerHost",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ConfiguredValue"
FROM "SYS"."M_INIFILE_CONTENTS"
WHERE "FILE_NAME" IN ('indexserver.ini')
  AND LOWER("SECTION") = 'authorization'
  AND LOWER("KEY") = 'internal_support_user_limit'
ORDER BY "FILE_NAME", "LAYER_NAME", "TENANT_NAME", "HOST";
```

**Notes:** System / Database scope. Opt-in. Requires approval for all visible layers. This setting limits grants of SAP_INTERNAL_HANA_SUPPORT; it does not list current grantees, establish grant expiry or prove least privilege. Verify release-specific semantics in the installed parameter reference; older standard-role documentation is supporting background only. No grant actions.

**References:** [Configuration parameter reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/009e68bc5f3c440cb31823a3ec4bb95b/f1b759affa5f444992736273afb7d9fe.html), [Standard database roles](https://help.sap.com/docs/SAP_HANA_ONE/102d9916bf77407ea3942fef93a47da8/de421861bb571014846288086be76719.html), [M_INIFILE_CONTENTS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20b16a7e75191014ae4bfdef8a652a22.html?version=2.0.07)

## SAPHANA-CFG-006 — Effective Security Parameter and Restart Evidence

Inspect service-resolved settings for the small configuration allowlist used above.

```sql
SELECT
    'SAPHANA-CFG-006' AS "CheckId",
    CURRENT_UTCTIMESTAMP AS "CollectedAtUtc",
    "HOST" AS "ServiceHost",
    "PORT" AS "ServicePort",
    "FILE_NAME" AS "FileName",
    "SECTION" AS "SectionName",
    "KEY" AS "ParameterName",
    "VALUE" AS "ReportedEffectiveValue",
    "RAW_VALUE" AS "RawConfiguredValue",
    "LAYER_NAME" AS "SourceLayer",
    "RESTART_REQUIRED" AS "RestartRequired"
FROM "SYS"."M_CONFIGURATION_PARAMETER_VALUES"
WHERE ("FILE_NAME" IN ('global.ini', 'indexserver.ini', 'nameserver.ini')
       AND LOWER("SECTION") = 'session'
       AND LOWER("KEY") IN ('idle_connection_timeout', 'statement_timeout'))
   OR ("FILE_NAME" = 'global.ini' AND LOWER("SECTION") = 'authorization'
       AND LOWER("KEY") = 'secure_client_parameter')
   OR ("FILE_NAME" = 'indexserver.ini' AND LOWER("SECTION") = 'authorization'
       AND LOWER("KEY") = 'internal_support_user_limit')
ORDER BY "HOST", "PORT", "FILE_NAME", "SECTION", "KEY";
```

**Notes:** System / Database scope. Opt-in. Requires system-wide approval for visible services/layers; the view has a global-layer perspective. Use only after confirming the installed column names and meanings (see CFG-007); if unavailable, use owner evidence. Do not infer database identity from host/port alone. Pending restart or differences between raw and resolved values require interpretation, not a restart. No unfiltered parameter dump.

**References:** [Database-specific configuration parameters](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/4e763ae2b4eb415f956da2d22c1b45d9.html?version=2.0.07), [Configuration framework and restart indicators](https://community.sap.com/t5/technology-blog-posts-by-sap/configuration-framework-improvements-as-of-sap-hana-2-sp04/ba-p/13410482), [Configuration parameter reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/009e68bc5f3c440cb31823a3ec4bb95b/f1b759affa5f444992736273afb7d9fe.html)

## SAPHANA-CFG-007 — Configuration Layer and Applicability Correlation

Reconcile stored entries, reported service state and the installed parameter definitions.

```text
For the four named parameters in CFG-002 through CFG-005, use existing approved
configuration evidence, or the cockpit configuration display if safely scoped.
In the installed parameter reference, verify exact file, section, key, unit,
default, allowed values and permitted layers. Record the installed revision.
Confirm the columns and meanings of M_CONFIGURATION_PARAMETER_VALUES using
the installed SQL reference or catalog column metadata (names/types only).
Compare stored layer evidence with CFG-006 or equivalent sanitized owner evidence.
Record which database/service each value applies to, pending restarts, approved
overrides and missing evidence. Do not assume a global layer belongs to a tenant.
Do not change parameters, reconfigure or restart services.
```

**Notes:** System / Database scope. Manual-only. If cockpit display or catalog visibility is too broad, request a filtered existing extract. DEFAULT, SYSTEM, DATABASE and HOST entries are not interchangeable; actual precedence/applicability depends on parameter and deployment. Missing explicit entries are not automatically defaults.

**References:** [Database-specific configuration parameters](https://help.sap.com/docs/SAP_HANA_PLATFORM/78209c1d3a9b41cd8624338e42a12bf6/4e763ae2b4eb415f956da2d22c1b45d9.html?version=2.0.07), [CONFIGURATION_PARAMETER_PROPERTIES](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/e8c6c69d693b401bb8d9a35373ebbeb4.html), [Configuration parameter reference](https://help.sap.com/docs/SAP_HANA_PLATFORM/009e68bc5f3c440cb31823a3ec4bb95b/f1b759affa5f444992736273afb7d9fe.html), [Configuration framework and restart indicators](https://community.sap.com/t5/technology-blog-posts-by-sap/configuration-framework-improvements-as-of-sap-hana-2-sp04/ba-p/13410482)
