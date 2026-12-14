# SPDX-License-Identifier: MIT
"""Offline collector integration tests with synthetic CLI responses."""
import collections
import contextlib
import importlib.util
import io
import json
from pathlib import Path
import re
import sys
import unittest
from unittest.mock import patch

from test_common import GuardTests, ACCOUNT, REGION, ARN, response

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('tsr_aws_collector', ROOT / 'collect-all.py')
collector = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(collector)


class CollectorTests(unittest.TestCase):
    def test_inventory_matches_docs(self):
        checks = collector.load_checks()
        docs = {}
        for path in (ROOT / 'checks').glob('*.md'):
            sections = re.split(r'^## (AWS-[A-Z]+-\d{3}) — (.+)$', path.read_text(encoding='utf-8'), flags=re.M)
            for i in range(1, len(sections), 3):
                check_id, title, body = sections[i:i+3]
                self.assertNotIn(check_id, docs)
                notes = re.search(r'^\*\*Notes:\*\* (.+)$', body, re.M)[1]
                mode = 'Manual-only' if notes.startswith('Manual-only.') else 'Opt-in' if notes.startswith('Opt-in.') else 'Default'
                scope = re.search(r'\b(Connection|Account|Region|Organization) scope\.', notes)
                docs[check_id] = (title, mode, scope[1] if scope else None)
        self.assertEqual(len(docs), 141)
        self.assertEqual(collections.Counter(v[1] for v in docs.values()), {'Default': 5, 'Opt-in': 30, 'Manual-only': 106})
        self.assertEqual({k: (v.title, v.mode, v.scope) for k, v in checks.items()},
                         {k: v for k, v in docs.items() if v[1] != 'Manual-only'})

    def test_missing_module_fails_before_runner(self):
        with patch.object(collector, 'MODULES', (('not-a-module', 'SYS'),)), patch.object(collector, 'run_module') as runner, contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(collector.main(), 1)
            runner.assert_not_called()

    def test_duplicate_module_fails_before_runner(self):
        with patch.object(collector, 'MODULES', (collector.MODULES[0],) * 2), patch.object(collector, 'run_module') as runner, contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(collector.main(), 1)
            runner.assert_not_called()


class CollectorExecutionTests(unittest.TestCase):
    # Reuse the existing mock CLI fixture without inheriting its test methods.
    setUp = GuardTests.setUp
    fake_cli = GuardTests.fake_cli

    def invoke(self, *args, with_target=True):
        argv = ['collect-all.py']
        if with_target:
            argv += ['--expected-account-id', ACCOUNT, '--region', REGION, '--expected-principal-arn', ARN]
        with patch.object(sys, 'argv', argv + list(args)), contextlib.redirect_stdout(io.StringIO()) as out, contextlib.redirect_stderr(io.StringIO()):
            status = collector.main()
        return status, [json.loads(line) for line in out.getvalue().splitlines()]

    def test_list_offline(self):
        status, rows = self.invoke('--list', with_target=False)
        self.assertEqual(status, 0)
        self.assertEqual(len(rows), 35)
        self.mock.assert_not_called()

    def test_invalid_selection_before_any_cli(self):
        for ids in [('AWS-SYS-001', 'AWS-GOV-001'), ('AWS-SYS-001', 'AWS-SYS-001'), ('AWS-XXX-999',)]:
            with self.assertRaises(SystemExit) as error:
                self.invoke('--check-id', *ids)
            self.assertEqual(error.exception.code, 2)
        self.mock.assert_not_called()

    def test_default_dispatch_across_modules(self):
        self.pages = [response({'RegionName': REGION, 'RegionOptStatus': 'ENABLED'}),
                      response(dict.fromkeys(('Users', 'Groups', 'Roles', 'Policies', 'InstanceProfiles'), 0)),
                      response(dict.fromkeys(('AccountMFAEnabled', 'AccountAccessKeysPresent', 'AccountPasswordPresent', 'AccountSigningCertificatesPresent'), 0)),
                      response(dict.fromkeys(('MinimumPasswordLength', 'RequireSymbols', 'RequireNumbers', 'RequireUppercaseCharacters', 'RequireLowercaseCharacters', 'AllowUsersToChangePassword', 'ExpirePasswords'), 0))]
        status, rows = self.invoke()
        self.assertEqual(status, 0)
        self.assertEqual([r['CheckId'] for r in rows], ['AWS-SYS-001', 'AWS-SYS-002', 'AWS-SYS-003', 'AWS-CFG-001', 'AWS-CFG-002'])
        self.assertTrue(all(r['Status'] == 'collected' for r in rows))
        self.assertEqual(sum(call.args[0][1:] == ['--version'] for call in self.mock.call_args_list), 1)
        self.assertEqual(self.pages, [])

    def test_explicit_opt_in_replaces_defaults(self):
        self.pages = [response({'EbsEncryptionByDefault': True})]
        status, rows = self.invoke('--check-id', 'AWS-ENC-001')
        self.assertEqual(status, 0)
        self.assertEqual([r['CheckId'] for r in rows], ['AWS-ENC-001'])

    def test_failure_preserves_evidence_and_stops(self):
        self.pages = [response(None, 254, b'AccessDenied private details')]
        status, rows = self.invoke('--check-id', 'AWS-SYS-001', 'AWS-CFG-001', 'AWS-ENC-001')
        self.assertEqual(status, 1)
        self.assertEqual([(r['CheckId'], r['Status']) for r in rows], [('AWS-SYS-001', 'collected'), ('AWS-CFG-001', 'access_denied')])
        self.assertNotIn('private details', str(rows))
        self.assertFalse(any(call.args[0][1:3] == ['ec2', 'get-ebs-encryption-by-default'] for call in self.mock.call_args_list))

    def test_wrong_identity_stops_before_checks(self):
        self.identity['Account'] = '999999999999'
        status, rows = self.invoke()
        self.assertEqual(status, 1)
        self.assertEqual(rows, [])
        self.assertEqual(self.mock.call_count, 2)


# Prevent unittest discovery from collecting the imported fixture's tests twice.
del GuardTests

if __name__ == '__main__':
    unittest.main()
