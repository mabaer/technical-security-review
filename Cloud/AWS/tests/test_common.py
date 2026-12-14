# SPDX-License-Identifier: MIT
"""Offline unit tests. No AWS CLI or credentials required; all calls are mocked."""
import contextlib
import io
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
from _common import Check, CollectionError, Session, isolated_environment, run_module, validate_target

ACCOUNT = '123456789012'
REGION = 'eu-central-1'
ARN = f'arn:aws:sts::{ACCOUNT}:assumed-role/ReviewRole/review-session'
IDENTITY = {'Account': ACCOUNT, 'Arn': ARN, 'UserId': 'synthetic-id'}
ENV = {'AWS_ACCESS_KEY_ID': 'synthetic', 'AWS_SECRET_ACCESS_KEY': 'synthetic',
       'AWS_SESSION_TOKEN': 'synthetic'}
ROW = {'Arn': f'arn:aws:iam::{ACCOUNT}:user/example'}


def response(data, code=0, stderr=b''):
    return subprocess.CompletedProcess([], code, json.dumps(data).encode(), stderr)


class GuardTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.addCleanup(patch.stopall)
        patch.dict(os.environ, ENV, clear=True).start()
        patch('_common.shutil.which', return_value='/synthetic/aws').start()
        self.mock = patch('_common.subprocess.run').start()
        self.pages = []
        self.identity = IDENTITY.copy()
        self.mock.side_effect = self.fake_cli

    def fake_cli(self, command, **kwargs):
        self.assertEqual(kwargs['stdin'], subprocess.DEVNULL)
        self.assertTrue(kwargs['capture_output'])
        self.assertNotIn('--no-verify-ssl', command)
        self.assertNotIn('--profile', command)
        self.assertNotIn('--endpoint-url', command)
        if command[1:] == ['--version']:
            return subprocess.CompletedProcess([], 0, b'aws-cli/2.0.0', b'')
        self.assertEqual(command[command.index('--region') + 1], REGION)
        if command[1:3] == ['sts', 'get-caller-identity']:
            return response(self.identity)
        return self.pages.pop(0)

    def session(self, max_pages=20):
        return Session(ACCOUNT, REGION, ARN, self.tmp.name, max_pages)

    def inventory(self, session):
        return session.list_rows('iam', 'list-users', 'Users[].{Arn:Arn}',
                                 required=('Arn',), account_arn=True)

    def test_validate_rejects_bad_scope(self):
        for account, region, arn in [('abc', REGION, ARN), (ACCOUNT, 'us-gov-west-1', ARN),
              (ACCOUNT, REGION, f'arn:aws:iam::{ACCOUNT}:root'), (ACCOUNT, REGION, ARN.replace('aws:', 'aws-cn:'))]:
            with self.assertRaises(CollectionError):
                validate_target(account, region, arn)

    def test_isolated_environment(self):
        env = isolated_environment(self.tmp.name, {**ENV, 'AWS_PROFILE':'other',
            'AWS_ENDPOINT_URL':'https://example.invalid', 'AWS_ROLE_ARN':ARN,
            'AWS_WEB_IDENTITY_TOKEN_FILE':'/tmp/token', 'AWS_CONTAINER_CREDENTIALS_FULL_URI':'https://example.invalid',
            'HTTPS_PROXY':'https://example.invalid', 'AWS_CA_BUNDLE':'/tmp/ca'})
        for name in ('AWS_PROFILE','AWS_ENDPOINT_URL','AWS_ROLE_ARN','AWS_WEB_IDENTITY_TOKEN_FILE',
                     'AWS_CONTAINER_CREDENTIALS_FULL_URI','HTTPS_PROXY','AWS_CA_BUNDLE'):
            self.assertNotIn(name, env)
        self.assertEqual(env['AWS_EC2_METADATA_DISABLED'], 'true')
        self.assertEqual(env['AWS_MAX_ATTEMPTS'], '1')
        self.assertEqual(Path(env['AWS_CONFIG_FILE']).read_text(), '')
        self.assertEqual(Path(env['AWS_SHARED_CREDENTIALS_FILE']).read_text(), '')

    def test_no_credential_fallback(self):
        with self.assertRaises(CollectionError):
            isolated_environment(self.tmp.name, {'AWS_PROFILE':'other'})

    def test_wrong_account_rejected(self):
        self.identity['Account'] = '999999999999'
        with self.assertRaises(CollectionError):
            self.session()
        self.assertEqual(self.mock.call_count, 2)

    def test_principal_change_rejected(self):
        s = self.session()
        self.identity['UserId'] = 'changed'
        with self.assertRaises(CollectionError):
            s.read('iam','get-account-summary','SummaryMap')

    def test_pagination_resume(self):
        s = self.session()
        self.pages = [response({'Rows':[ROW], 'NextToken':'opaque-token'}),
                      response({'Rows':[{'Arn':ROW['Arn']+'2'}], 'NextToken':None})]
        self.assertEqual(len(self.inventory(s)), 2)
        self.assertTrue(any('--starting-token=opaque-token' in call.args[0] for call in self.mock.call_args_list))

    def test_empty_page_with_token(self):
        s = self.session()
        self.pages = [response({'Rows':[], 'NextToken':'opaque-token'}),
                      response({'Rows':[ROW], 'NextToken':None})]
        self.assertEqual(self.inventory(s), [ROW])

    def test_repeated_token(self):
        s = self.session()
        self.pages = [response({'Rows':[], 'NextToken':'repeat'}) for _ in range(2)]
        with self.assertRaisesRegex(CollectionError, 'repeated'):
            self.inventory(s)

    def test_page_limit(self):
        s = self.session(1)
        self.pages = [response({'Rows':[ROW], 'NextToken':'more'})]
        with self.assertRaisesRegex(CollectionError, 'limit'):
            self.inventory(s)

    def test_duplicate_and_out_of_scope_rows(self):
        s = self.session()
        for rows in ([ROW, ROW], [{'Arn':'arn:aws:iam::999999999999:user/example'}]):
            self.pages = [response({'Rows':rows, 'NextToken':None})]
            with self.assertRaises(CollectionError):
                self.inventory(s)

    def test_missing_metadata(self):
        s = self.session()
        self.pages = [response({'Rows':[]})]
        with self.assertRaises(CollectionError):
            self.inventory(s)

    def test_no_raw_error_output(self):
        s = self.session()
        self.pages = [response(None, 254, b'AccessDenied private diagnostic text')]
        with self.assertRaises(CollectionError) as error:
            s.read('iam','get-account-summary','SummaryMap')
        self.assertIn('AccessDenied', str(error.exception))
        self.assertNotIn('private diagnostic', str(error.exception))

    def test_list_offline(self):
        checks = {'AWS-SYS-001':Check('Example','Default','Account',lambda s: {})}
        with patch.object(sys, 'argv', ['test', '--list']), contextlib.redirect_stdout(io.StringIO()) as out:
            self.assertEqual(run_module(checks), 0)
        self.assertEqual(json.loads(out.getvalue())['CheckId'], 'AWS-SYS-001')
        self.mock.assert_not_called()

    def test_invalid_selection_before_cli(self):
        checks = {'AWS-SYS-001':Check('Example','Default','Account',lambda s: {})}
        with patch.object(sys, 'argv', ['test', '--check-id', 'AWS-SYS-999']), contextlib.redirect_stderr(io.StringIO()):
            with self.assertRaises(SystemExit):
                run_module(checks)
        self.mock.assert_not_called()

    def test_module_stops_on_failure(self):
        def fail(s):
            return s.read('iam','get-account-summary','SummaryMap')
        def must_not_run(s):
            self.fail('Subsequent check executed')
        checks = {'AWS-SYS-001':Check('Example','Default','Account',fail),
                  'AWS-SYS-002':Check('Example','Default','Account',must_not_run)}
        self.pages = [response(None, 254, b'AccessDenied')]
        argv = ['test', '--expected-account-id', ACCOUNT, '--region', REGION, '--expected-principal-arn', ARN]
        with patch.object(sys, 'argv', argv), contextlib.redirect_stdout(io.StringIO()) as out:
            self.assertEqual(run_module(checks), 1)
        self.assertEqual(json.loads(out.getvalue())['Status'], 'access_denied')


if __name__ == '__main__':
    unittest.main()
