#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Optional single-database collector. Review SQL and README before use."""
import argparse
import json
import os
import re
import sys
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
DOMAINS = ('system-information', 'security-configuration', 'authentication',
           'password-policy', 'account-management', 'privilege-management',
           'access-control', 'data-protection-and-tenant-isolation', 'logging-and-auditing',
           'encryption', 'network-security', 'integration-security', 'backup-and-recovery',
           'patch-management')
HEADER = re.compile(r'^-- (SAPHANA-[A-Z]+-\d{3}) \| (.*?) \| Scope: (.*?)(?: \| Mode: Opt-in)?$', re.M)
DOC = re.compile(r'^## (SAPHANA-[A-Z]+-\d{3}) — .*$', re.M)

@dataclass(frozen=True)
class Check:
    id: str
    title: str
    scope: str
    mode: str
    sql: str


def load_checks(root=HERE):
    """Fail closed on inventory drift; source is trusted, reviewed repository SQL."""
    checks = {}
    docs = {}
    expected_paths = set()
    for domain in DOMAINS:
        content = (root / 'checks' / (domain + '.md')).read_text(encoding='utf-8')
        headings = list(DOC.finditer(content))
        for i, h in enumerate(headings):
            cid = h[1]
            block = content[h.end():headings[i+1].start() if i+1 < len(headings) else len(content)]
            if cid in docs:
                raise ValueError('duplicate documentation ID: ' + cid)
            docs[cid] = (domain, block)
        for suffix, mode in (('.sql', 'default'), ('.opt-in.sql', 'opt-in')):
            path = root / 'scripts' / (domain + suffix)
            if not path.exists():
                continue
            expected_paths.add(path)
            source = path.read_text(encoding='utf-8')
            headers = list(HEADER.finditer(source))
            if not headers or any(line.strip() and not line.startswith('--') for line in source[:headers[0].start()].splitlines()):
                raise ValueError('invalid script header: ' + path.name)
            for i, h in enumerate(headers):
                cid, title, scope = h.groups()
                sql = source[h.end():headers[i+1].start() if i+1 < len(headers) else len(source)].strip()
                if cid in checks or cid not in docs or docs[cid][0] != domain:
                    raise ValueError('unexpected or duplicate script ID: ' + cid)
                block = docs[cid][1]
                fences = re.findall(r'```sql\n(.*?)\n```', block, re.S)
                if fences != [sql] or 'Manual-only.' in block or ('Opt-in.' in block) != (mode == 'opt-in'):
                    raise ValueError('documentation/script drift: ' + cid)
                # Conservative guard, not a SQL security parser. Reject additional statements.
                if (not sql.startswith('SELECT\n') or sql.count(';') != 1 or not sql.endswith(';')
                    or f"'{cid}' AS \"CheckId\"" not in sql or 'AS "CollectedAtUtc"' not in sql
                    or re.search(r'(?im)^\s*(?:--|/\*|INSERT\b|UPDATE\b|DELETE\b|CALL\b|DO\b|ALTER\b|CREATE\b|DROP\b|GRANT\b|REVOKE\b|SET\b)', sql)):
                    raise ValueError('unexpected SQL structure: ' + cid)
                if (mode == 'opt-in') != h[0].endswith(' | Mode: Opt-in'):
                    raise ValueError('mode header mismatch: ' + cid)
                if mode == 'default' and scope not in ('Database', 'Connection'):
                    raise ValueError('extended scope in default: ' + cid)
                checks[cid] = Check(cid, title, scope, mode, sql)
    if set((root / 'scripts').glob('*.sql')) != expected_paths:
        raise ValueError('unexpected domain script')
    for cid, (_, block) in docs.items():
        if cid not in checks and 'Manual-only.' not in block:
            raise ValueError('missing script or manual classification: ' + cid)
    for domain in {cid.split('-')[1] for cid in docs}:
        nums = sorted(int(cid.split('-')[2]) for cid in docs if cid.split('-')[1] == domain)
        if nums != list(range(1, len(nums)+1)):
            raise ValueError('nonsequential domain: ' + domain)
    if 'SAPHANA-SYS-001' not in checks:
        raise ValueError('identity check missing')
    return checks, docs


def select_checks(checks, opts, extended, database):
    if len(opts) != len(set(opts)):
        raise ValueError('duplicate opt-in ID')
    for cid in opts:
        c = checks.get(cid)
        if c is None or c.mode != 'opt-in':
            raise ValueError('not an automated opt-in check: ' + cid)
        if c.scope not in ('Database', 'Connection') and not extended:
            raise ValueError('extended scope approval required: ' + cid)
        if ('SystemDB' in c.scope or c.scope == 'System' or cid == 'SAPHANA-SYS-006') and database != 'SYSTEMDB':
            raise ValueError('SYSTEMDB required: ' + cid)
    selected = [c for c in checks.values() if c.mode == 'default'] + [checks[cid] for cid in opts]
    return sorted(selected, key=lambda c: c.id != 'SAPHANA-SYS-001')


def utc():
    return datetime.now(timezone.utc).isoformat()


def emit(out, record):
    out.write(json.dumps(record, ensure_ascii=False, default=str) + '\n')
    out.flush()


def fetch(conn, sql, limit):
    cursor = conn.cursor()
    try:
        cursor.execute(sql.rstrip(';'))
        columns = [d[0] for d in cursor.description]
        if (not columns or any(not isinstance(name, str) or not name.strip() for name in columns)
                or len({name.casefold() for name in columns}) != len(columns)):
            raise ValueError('invalid result columns')
        rows = []
        while len(rows) <= limit:
            batch = cursor.fetchmany(min(256, limit + 1 - len(rows)))
            if not batch:
                break
            for row in batch:
                if len(row) != len(columns):
                    raise ValueError('invalid evidence row width')
                rows.append(list(row))
        return columns, rows[:limit], len(rows) > limit
    finally:
        cursor.close()


def restricted_diagnostic(exc):
    result = {'error_type': type(exc).__name__}
    # hdbcli DB-API errors commonly carry a numeric code as their first argument.
    if exc.args and type(exc.args[0]) is int:
        result['error_code'] = exc.args[0]
    return result


def run(conn, selected, sid, database, out, limit):
    """One connection; stop on first execution/identity error; no retry."""
    failed = False
    incomplete = False
    for c in selected:
        record = {'check_id': c.id, 'scope': c.scope, 'mode': c.mode, 'utc': utc()}
        if failed:
            emit(out, dict(record, status='not_run', reason='earlier failure'))
            continue
        try:
            columns, rows, capped = fetch(conn, c.sql, limit)
            if ('CheckId' not in columns or 'CollectedAtUtc' not in columns
                    or any(r[columns.index('CheckId')] != c.id or r[columns.index('CollectedAtUtc')] is None
                           for r in rows)):
                raise ValueError('unexpected result shape or check metadata')
            if c.id == 'SAPHANA-SYS-001':
                # Do not publish unexpected target identity or proceed on unavailable metadata.
                if (capped or len(rows) != 1 or 'SystemId' not in columns or 'DatabaseName' not in columns
                    or rows[0][columns.index('SystemId')] != sid or rows[0][columns.index('DatabaseName')] != database):
                    emit(out, dict(record, status='error', reason='target identity unavailable or mismatch'))
                    failed = True
                    continue
            status = 'partial' if capped or not rows else 'collected'
            incomplete |= status == 'partial'
            emit(out, dict(record, status=status, columns=columns, rows=rows,
                           reason='row cap reached' if capped else 'empty result; inconclusive' if not rows else None))
        except Exception as exc:
            # Never include free-text provider messages in collector evidence.
            emit(out, dict(record, status='error', diagnostic='Query execution or result validation failed.',
                           **restricted_diagnostic(exc)))
            failed = True
    return 2 if failed or incomplete else 0


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--list', action='store_true', help='offline inventory; no connection')
    p.add_argument('--key', help='existing caller-managed hdbuserstore key')
    p.add_argument('--expected-sid')
    p.add_argument('--expected-database')
    p.add_argument('--revision', help='repository revision recorded with evidence')
    p.add_argument('--output', type=Path, help='new JSONL file outside repository in protected directory')
    p.add_argument('--opt-in', action='append', default=[], metavar='CHECK_ID')
    p.add_argument('--approve-extended-scope', action='store_true', help='all visible layers, hosts, system/landscape metadata for named checks approved')
    p.add_argument('--ssl-trust-store', help='optional approved client CA store path')
    p.add_argument('--max-rows', type=int, default=10000, help='local per-check row cap; not a server cost limit')
    a = p.parse_args(argv)
    try:
        checks, docs = load_checks()
        if a.list:
            for cid in docs:
                c = checks.get(cid)
                print(cid, c.mode if c else 'manual-only', c.scope if c else '', sep='\t')
            return 0
        if not all((a.key, a.expected_sid, a.expected_database, a.revision, a.output)) or a.max_rows < 1:
            p.error('key, expected SID/database, revision, output and positive max-rows required')
        selected = select_checks(checks, a.opt_in, a.approve_extended_scope, a.expected_database)
        if a.output.resolve().is_relative_to(HERE.parent.parent):
            raise ValueError('output must be outside repository')
        from hdbcli import dbapi
        kwargs = dict(key=a.key, encrypt=True, sslValidateCertificate=True, reconnect=False,
                      allowReconnectOnSelect=False, distribution='OFF')
        if a.ssl_trust_store:
            kwargs['sslTrustStore'] = a.ssl_trust_store
        # Exclusive creation; no existing output overwritten. Parent must already be protected.
        fd = os.open(a.output, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
        with os.fdopen(fd, 'w', encoding='utf-8') as out:
            emit(out, {'type': 'run', 'utc': utc(), 'revision': a.revision, 'expected_sid': a.expected_sid,
                       'expected_database': a.expected_database, 'selected': [c.id for c in selected],
                       'extended_scope_approved': a.approve_extended_scope, 'max_rows': a.max_rows})
            try:
                conn = dbapi.connect(**kwargs)
            except Exception as exc:
                # Do not record potentially credential-bearing connection diagnostics.
                emit(out, {'type': 'connection', 'status': 'error', **restricted_diagnostic(exc)})
                for c in selected:
                    emit(out, {'check_id': c.id, 'utc': utc(), 'status': 'not_run', 'reason': 'connection failed'})
                return 2
            try:
                status = run(conn, selected, a.expected_sid, a.expected_database, out, a.max_rows)
            finally:
                try:
                    conn.close()
                except Exception as exc:
                    emit(out, {'type': 'connection_cleanup', 'status': 'error', **restricted_diagnostic(exc)})
                    status = 2
            return status
    except Exception:
        print('Collector stopped: setup, local I/O or collection failed. No raw exception returned.', file=sys.stderr)
        return 2


if __name__ == '__main__':
    sys.exit(main())
