#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Offline tests only; fake driver results are not SAP runtime validation."""
import importlib.util
import io
import json
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('hana_collector', Path(__file__).with_name('collect-all.py'))
m = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = m
spec.loader.exec_module(m)


class FakeConnection:
    def __init__(self, checks, database='TENANT1', error=None, empty=None, capped=None, malformed=None):
        self.checks = {c.sql.rstrip(';'): c.id for c in checks}
        self.database, self.error, self.empty, self.capped = database, error, empty, capped
        self.executed = []
        self.malformed = malformed

    def cursor(self):
        return FakeCursor(self)


class FakeCursor:
    def __init__(self, conn):
        self.conn = conn

    def execute(self, sql):
        c = self.conn
        cid = c.checks[sql]
        c.executed.append(cid)
        if cid == c.error:
            raise RuntimeError(123, 'mock native SQL failure MOCK_SECRET_DO_NOT_EXPORT')
        self.description = [('CheckId',), ('CollectedAtUtc',)]
        self.rows = [[cid, 'time']]
        if cid == 'SAPHANA-SYS-001':
            self.description += [('SystemId',), ('DatabaseName',)]
            self.rows = [[cid, 'time', 'ABC', c.database]]
        if cid == c.empty:
            self.rows = []
        if cid == c.capped:
            self.rows *= 3
        if c.malformed and cid == c.malformed[0]:
            mode = c.malformed[1]
            if mode == 'short': self.rows[0].pop()
            elif mode == 'long': self.rows[0].append('extra')
            elif mode == 'duplicate': self.description[1] = ('checkid',)
            elif mode == 'blank': self.description[1] = (' ',)
            elif mode == 'missing': self.description = None
            elif mode == 'wrong-id': self.rows[0][0] = 'WRONG'
            elif mode == 'null-time': self.rows[0][1] = None
            elif mode == 'missing-time': self.description[1] = ('Other',)

    def fetchmany(self, n):
        rows, self.rows = self.rows[:n], self.rows[n:]
        return rows

    def close(self):
        pass


class CollectorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.checks, cls.docs = m.load_checks()
        cls.selected = m.select_checks(cls.checks, [], False, 'TENANT1')

    def test_inventory(self):
        self.assertEqual(len(self.docs), 125)
        self.assertEqual(len(self.checks), 66)
        self.assertEqual(len(self.selected), 27)
        self.assertEqual(sum(c.mode == 'opt-in' for c in self.checks.values()), 39)
        self.assertEqual(self.selected[0].id, 'SAPHANA-SYS-001')

    def test_selection(self):
        s = m.select_checks(self.checks, ['SAPHANA-ACC-002'], False, 'TENANT1')
        self.assertEqual(len(s), 28)
        self.assertEqual(s[-1].id, 'SAPHANA-ACC-002')
        self.assertEqual(len(m.select_checks(self.checks, [c.id for c in self.checks.values() if c.mode == 'opt-in'], True, 'SYSTEMDB')), 66)

    def test_reject_invalid_selection(self):
        for ids, extended, db in [(['SAPHANA-PAT-001'], False, 'TENANT1'),
                                  (['SAPHANA-SYS-001'], False, 'TENANT1'),
                                  (['SAPHANA-ACC-002'] * 2, False, 'TENANT1'),
                                  (['SAPHANA-CFG-002'], False, 'TENANT1'),
                                  (['SAPHANA-DAT-001'], True, 'TENANT1'),
                                  (['SAPHANA-SYS-006'], True, 'TENANT1'),
                                  (['SAPHANA-INT-009'], True, 'TENANT1')]:
            with self.subTest(ids=ids), self.assertRaises(ValueError):
                m.select_checks(self.checks, ids, extended, db)

    def run_fake(self, **kwargs):
        conn = FakeConnection(self.selected, **kwargs)
        out = io.StringIO()
        status = m.run(conn, self.selected, 'ABC', 'TENANT1', out, 2)
        return conn, status, [json.loads(l) for l in out.getvalue().splitlines()]

    def test_success(self):
        conn, status, rows = self.run_fake()
        self.assertEqual(status, 0)
        self.assertEqual(len(conn.executed), 27)
        self.assertTrue(all(r['status'] == 'collected' for r in rows))

    def test_identity_mismatch(self):
        conn, status, rows = self.run_fake(database='WRONG')
        self.assertEqual(conn.executed, ['SAPHANA-SYS-001'])
        self.assertEqual(status, 2)
        self.assertNotIn('WRONG', json.dumps(rows))
        self.assertTrue(all(r['status'] == 'not_run' for r in rows[1:]))

    def test_empty_identity(self):
        conn, status, rows = self.run_fake(empty='SAPHANA-SYS-001')
        self.assertEqual(len(conn.executed), 1)
        self.assertEqual(status, 2)
        self.assertEqual(rows[0]['status'], 'error')

    def test_sql_failure(self):
        conn, status, rows = self.run_fake(error='SAPHANA-SYS-002')
        self.assertEqual(len(conn.executed), 2)
        self.assertEqual(status, 2)
        self.assertEqual(rows[1]['diagnostic'], 'Query execution or result validation failed.')
        self.assertEqual(rows[1]['error_type'], 'RuntimeError')
        self.assertEqual(rows[1]['error_code'], 123)
        self.assertNotIn('MOCK_SECRET_DO_NOT_EXPORT', json.dumps(rows))
        self.assertTrue(all(r['status'] == 'not_run' for r in rows[2:]))

    def test_malformed_evidence(self):
        for mode in ('short', 'long', 'duplicate', 'blank', 'missing', 'wrong-id', 'null-time', 'missing-time'):
            with self.subTest(mode=mode):
                conn, status, rows = self.run_fake(malformed=('SAPHANA-SYS-002', mode))
                self.assertEqual(status, 2)
                self.assertEqual(len(conn.executed), 2)
                self.assertEqual(rows[0]['status'], 'collected')
                self.assertEqual(rows[1]['status'], 'error')
                self.assertNotIn('rows', rows[1])
                self.assertTrue(all(r['status'] == 'not_run' for r in rows[2:]))

    def test_malformed_identity(self):
        conn, status, rows = self.run_fake(malformed=('SAPHANA-SYS-001', 'short'))
        self.assertEqual(status, 2)
        self.assertEqual(len(conn.executed), 1)
        self.assertEqual(rows[0]['status'], 'error')
        self.assertNotIn('rows', rows[0])

    def test_cleanup_error(self):
        with patch.object(FakeCursor, 'close', side_effect=RuntimeError('MOCK_SECRET_DO_NOT_EXPORT')):
            conn, status, rows = self.run_fake()
        self.assertEqual(status, 2)
        self.assertEqual(len(conn.executed), 1)
        self.assertEqual(rows[0]['status'], 'error')
        self.assertNotIn('MOCK_SECRET_DO_NOT_EXPORT', json.dumps(rows))

    def test_restricted_diagnostic(self):
        self.assertEqual(m.restricted_diagnostic(RuntimeError('MOCK_SECRET_DO_NOT_EXPORT')), {'error_type': 'RuntimeError'})
        self.assertEqual(m.restricted_diagnostic(RuntimeError(123, 'MOCK_SECRET_DO_NOT_EXPORT')), {'error_type': 'RuntimeError', 'error_code': 123})

    def test_partial(self):
        conn, status, rows = self.run_fake(empty='SAPHANA-SYS-002', capped='SAPHANA-SYS-003')
        self.assertEqual(len(conn.executed), 27)
        self.assertEqual(status, 2)
        self.assertEqual(rows[1]['status'], 'partial')
        self.assertEqual(rows[2]['status'], 'partial')
        self.assertEqual(len(rows[2]['rows']), 2)

    def test_reject_script_drift(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            for name in ('checks', 'scripts'):
                shutil.copytree(m.HERE / name, root / name)
            path = root / 'scripts/system-information.sql'
            path.write_text(path.read_text() + '\nDELETE FROM X;\n')
            with self.assertRaises(ValueError):
                m.load_checks(root)

    def test_reject_missing_script(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            for name in ('checks', 'scripts'):
                shutil.copytree(m.HERE / name, root / name)
            (root / 'scripts/system-information.sql').unlink()
            with self.assertRaises(ValueError):
                m.load_checks(root)


if __name__ == '__main__':
    unittest.main(verbosity=2)
