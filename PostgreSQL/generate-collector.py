#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Generate the psql collector offline from trusted, reviewed domain SQL."""
import argparse
import re
from pathlib import Path
from collections import Counter

ROOT = Path(__file__).resolve().parent
HEADER = re.compile(r'^-- (PGSQL-[A-Z]+-[0-9]{3}) \| ([^\r\n|]+) \| Scope: (Instance|Database|Connection)$', re.M)
DOC = re.compile(r'^## (PGSQL-[A-Z]+-[0-9]{3}) — (.+)$', re.M)


def inventory(root=ROOT):
    seen, documented, result = set(), {}, []
    for path in sorted((root / 'checks').glob('*.md')):
        text = path.read_text(encoding='utf-8')
        matches = list(DOC.finditer(text))
        for i, match in enumerate(matches):
            id_, title = match.groups()
            if id_ in documented:
                raise ValueError(f'Duplicate documented ID: {id_}')
            body = text[match.end():matches[i+1].start() if i+1 < len(matches) else len(text)]
            documented[id_] = (path.stem, title, body)
    files = sorted((root / 'scripts').glob('*.sql'))
    if not files:
        raise ValueError('No domain scripts found')
    for path in files:
        if path.is_symlink() or not path.is_file():
            raise ValueError(f'Linked or nonregular script: {path.name}')
        text = path.read_text(encoding='utf-8')
        matches = list(HEADER.finditer(text))
        if not matches or len(matches) != len(re.findall(r'^-- PGSQL-', text, re.M)):
            raise ValueError(f'Malformed annotations: {path.name}')
        if any(line.strip() and not line.startswith('-- ') for line in text[:matches[0].start()].splitlines()):
            raise ValueError(f'Unexpected script preamble: {path.name}')
        for i, match in enumerate(matches):
            id_, title, scope = match.groups()
            query = text[match.end():matches[i+1].start() if i+1 < len(matches) else len(text)].strip()
            # Conservative structural check, NOT a SQL parser or security sandbox.
            if id_ in seen or not query.startswith('SELECT\n') or not query.endswith(';') or query.count(';') != 1 or '\\' in query or f"'{id_}' AS \"CheckId\"" not in query or 'AS "CollectedAtUtc"' not in query:
                raise ValueError(f'Invalid query block: {id_}')
            if id_ not in documented:
                raise ValueError(f'Missing documentation: {id_}')
            module, doc_title, body = documented[id_]
            if (module, doc_title) != (path.stem, title) or query not in [b.strip() for b in re.findall(r'```sql\n(.*?)\n```', body, re.S)] or re.search(r'\bmanual[- ]only\b', body, re.I):
                raise ValueError(f'Documentation mismatch or manual-only check: {id_}')
            seen.add(id_)
            result.append((id_, title, scope, path.stem, query))
    for id_, (_, _, body) in documented.items():
        if id_ not in seen and not re.search(r'\bmanual[- ]only\b', body, re.I):
            raise ValueError(f'Unclassified documentation-only check: {id_}')
    return sorted(result), len(documented)

# Only psql's safely quoted literal interpolation is used for caller inputs.
# Context guards are deliberately separate from evidence queries to preserve
# their exact output and session configuration. Dedicated stable session required.
CONTEXT = '''SELECT pg_catalog.current_database()::pg_catalog.text AS db,
       SESSION_USER::pg_catalog.text AS session_user_name,
       CURRENT_USER::pg_catalog.text AS effective_user_name,
       pg_catalog.pg_backend_pid()::pg_catalog.text AS pid,
       pg_catalog.pg_postmaster_start_time()::pg_catalog.text AS server_start,
       a.backend_start::pg_catalog.text AS backend_start,
       pg_catalog.current_setting('server_version_num') AS version_num,
       pg_catalog.current_setting('search_path') AS path,
       pg_catalog.current_schemas(true)::pg_catalog.text AS resolved_path,
       COALESCE((pg_catalog.current_schemas(true))[1] OPERATOR(pg_catalog.=) 'pg_catalog'::pg_catalog.name
           AND pg_catalog.pg_my_temp_schema() OPERATOR(pg_catalog.=) 0::pg_catalog.oid, false) AS path_ok
FROM pg_catalog.pg_stat_activity AS a
WHERE a.pid OPERATOR(pg_catalog.=) pg_catalog.pg_backend_pid()'''


def literal(name):
    return f"CAST(:'{name}' AS pg_catalog.text) COLLATE pg_catalog.\"C\""


def guard(baseline=False):
    keys = ('db', 'session_user_name', 'effective_user_name', 'pid', 'server_start', 'backend_start', 'version_num', 'path', 'resolved_path')
    if baseline:
        pre = [rf'\unset base_{key}' for key in (*keys, 'path_ok')]
        pre += [CONTEXT, r'\gset base_', r'\set tsr_guard_ok false', r'\if :{?base_pid}']
        parts = [f"{literal('base_db')} = {literal('tsr_expected_database')}",
                 "CAST(:'base_version_num' AS pg_catalog.int4) BETWEEN 150000 AND 189999",
                 "CAST(:'base_path_ok' AS pg_catalog.bool)",
                 f"({literal('tsr_scope')} IN ('Instance', 'Database', 'Both'))",
                 f"({literal('tsr_expected_database')} <> '')"]
        pre += ['SELECT COALESCE(' + '\n    AND '.join(parts) + ', false) AS tsr_guard_ok', r'\gset', r'\endif']
    else:
        # One metadata roundtrip per guard; missing context produces false.
        parts = [f'c.{key} COLLATE pg_catalog."C" = {literal("base_" + key)}' for key in keys]
        parts.append('c.path_ok')
        pre = [r'\set tsr_guard_ok false', 'WITH c AS (\n' + CONTEXT + '\n) SELECT EXISTS (SELECT 1 FROM c WHERE ' + '\n    AND '.join(parts) + ') AS tsr_guard_ok', r'\gset']
    return '\n'.join(pre + [r'\if :tsr_guard_ok', r'\else',
        r'\echo TSR_ABORT: invalid scope, database, version, search path, or changed connection context.',
        "SELECT 'TSR guard rejected collection'::pg_catalog.int4;", r'\endif', ''])


def render(items):
    out = [r'''-- SPDX-License-Identifier: MIT
-- Technical Security Review | PostgreSQL | Generated psql collector
-- Generated by generate-collector.py; do not edit directly.
-- Requires psql 15–18, a dedicated trusted connection, no active transaction,
-- no automatic reconnect or transaction pooling. See README.md.
-- Invoke with -X -f and explicit -v tsr_scope / -v tsr_expected_database.
-- Do NOT use --single-transaction. This is a psql script, not generic SQL.
\set ON_ERROR_STOP on
\set AUTOCOMMIT on
\set ON_ERROR_ROLLBACK off
\set FETCH_COUNT 0
\set ECHO none
\pset pager off
\pset null '(NULL)'
\if :{?tsr_scope}
\else
\set tsr_scope ''
\endif
\if :{?tsr_expected_database}
\else
\set tsr_expected_database ''
\endif
\echo TSR_PREFLIGHT: validating scope and connection context.''', guard(True),
        '''SELECT CAST(:'tsr_scope' AS pg_catalog.text) COLLATE pg_catalog."C" IN ('Instance', 'Both') AS tsr_instance,
       CAST(:'tsr_scope' AS pg_catalog.text) COLLATE pg_catalog."C" IN ('Database', 'Both') AS tsr_database
\\gset
\\echo TSR_BEGIN''']
    for id_, title, scope, module, query in items:
        flag = {'Instance': 'tsr_instance', 'Database': 'tsr_database'}.get(scope)
        out.append(f'\n-- {id_} | {title} | Scope: {scope}')
        if flag:
            out.append(rf'\if :{flag}')
        out.extend([guard(), rf'\echo TSR_CHECK_BEGIN {id_}', query, guard(), rf'\echo TSR_CHECK_END {id_} collected'])
        if flag:
            out.extend([r'\else', rf'\echo TSR_CHECK_END {id_} not_run scope_excluded', r'\endif'])
    out.append(r'\echo TSR_COMPLETE')
    return '\n'.join(out) + '\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='Verify generated output without writing')
    args = parser.parse_args()
    items, total = inventory()
    generated = render(items)
    target = ROOT / 'collect-all.sql'
    if args.check:
        if not target.is_file() or target.read_bytes() != generated.encode('utf-8'):
            parser.exit(1, 'Generated collector is missing or stale.\n')
    else:
        target.write_bytes(generated.encode('utf-8'))
    print(f'{total} documented; {len(items)} automated; {dict(Counter(i[2] for i in items))}')


if __name__ == '__main__':
    main()
