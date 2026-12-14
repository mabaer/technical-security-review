# SPDX-License-Identifier: MIT
"""Synthetic CLI responses; no native CLI, credentials or network calls."""
import importlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
from _common import CollectionError, Session

ACCOUNT = '123456789012'
REGION = 'eu-central-1'
ARN = f'arn:aws:sts::{ACCOUNT}:assumed-role/ReviewRole/review-session'
IDENTITY = {'Account': ACCOUNT, 'Arn': ARN, 'UserId': 'synthetic-id'}
ENV = {'AWS_ACCESS_KEY_ID': 'synthetic', 'AWS_SECRET_ACCESS_KEY': 'synthetic', 'AWS_SESSION_TOKEN': 'synthetic'}
MODULES = ['logging-and-auditing', 'security-protection', 'backup-and-recovery', 'integration-and-trust-boundaries']
CHECKS = {k: v for name in MODULES for k, v in importlib.import_module(name).CHECKS.items()}

class ProtectionAndRecoveryTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.directory = tmp.name
        self.addCleanup(patch.stopall)
        patch.dict(os.environ, ENV, clear=True).start()
        patch('_common.shutil.which', return_value='/synthetic/aws').start()
        self.mock = patch('_common.subprocess.run').start()
        self.mock.side_effect = self.fake_cli
        self.responses = []
        self.operations = []

    def fake_cli(self, command, **kwargs):
        self.assertNotIn('--no-verify-ssl', command)
        self.assertNotIn('--endpoint-url', command)
        if command[1:] == ['--version']:
            return subprocess.CompletedProcess([], 0, b'aws-cli/2.0.0', b'')
        self.assertEqual(command[command.index('--region') + 1], REGION)
        if command[1:3] == ['sts', 'get-caller-identity']:
            payload = IDENTITY
        else:
            self.operations.append(command)
            payload = self.responses.pop(0)
        return subprocess.CompletedProcess([], 0, json.dumps(payload).encode(), b'')

    def collect(self, check, *payloads):
        self.responses = list(payloads)
        return CHECKS[check].run(Session(ACCOUNT, REGION, ARN, self.directory))

    def page(self, rows, token=None):
        return {'Rows': rows, 'NextToken': token}

    def test_inventory(self):
        self.assertEqual(len(CHECKS), 5)
        self.assertTrue(all(c.mode == 'Opt-in' and c.scope == 'Region' for c in CHECKS.values()))

    def test_trail_scope_and_organization_filter(self):
        row = {'TrailARN': f'arn:aws:cloudtrail:{REGION}:{ACCOUNT}:trail/local', 'HomeRegion': REGION,
               'IsOrganizationTrail': False, 'IsMultiRegionTrail': True, 'IncludeGlobalServiceEvents': True,
               'LogFileValidationEnabled': False, 'KmsKeyId': None}
        org = {**row, 'IsOrganizationTrail': True, 'TrailARN': 'organization-metadata-not-emitted'}
        self.assertEqual(self.collect('AWS-LOG-001', {'Rows': [row, org]}), [row])
        self.assertIn('--no-include-shadow-trails', self.operations[-1])
        for bad in [{**row, 'HomeRegion': 'us-east-1'}, {**row, 'TrailARN': row['TrailARN'].replace(ACCOUNT, '999999999999')},
                    {**row, 'IsOrganizationTrail': None}, {**row, 'LogFileValidationEnabled': None}]:
            with self.assertRaises(CollectionError):
                self.collect('AWS-LOG-001', {'Rows': [bad]})
        with self.assertRaises(CollectionError):
            self.collect('AWS-LOG-001', {'Rows': [row, row]})

    def test_hub_configuration(self):
        row = {'HubArn': f'arn:aws:securityhub:{REGION}:{ACCOUNT}:hub/default', 'AutoEnableControls': False}
        self.assertEqual(self.collect('AWS-PRO-001', row), row)
        for bad in [{**row, 'HubArn': row['HubArn'].replace(REGION, 'us-east-1')}, {**row, 'AutoEnableControls': None}]:
            with self.assertRaises(CollectionError):
                self.collect('AWS-PRO-001', bad)

    def test_vault_scope_and_pagination(self):
        row = {'BackupVaultArn': f'arn:aws:backup:{REGION}:{ACCOUNT}:backup-vault:one', 'Locked': None}
        other = {**row, 'BackupVaultArn': row['BackupVaultArn'].replace(':one', ':two')}
        self.assertEqual(self.collect('AWS-BAK-001', self.page([row], 'resume'), self.page([other])), [row, other])
        self.assertIn('--starting-token=resume', self.operations[-1])
        for arn in [row['BackupVaultArn'].replace(ACCOUNT, '999999999999'), row['BackupVaultArn'].replace(REGION, 'us-east-1')]:
            with self.assertRaises(CollectionError):
                self.collect('AWS-BAK-001', self.page([{**row, 'BackupVaultArn': arn}]))
        with self.assertRaises(CollectionError):
            self.collect('AWS-BAK-001', self.page([row], 'resume'), self.page([row]))

    def test_plan_identity(self):
        row = {'BackupPlanArn': f'arn:aws:backup:{REGION}:{ACCOUNT}:plan:abc', 'BackupPlanId': 'abc', 'LastExecutionDate': None}
        self.assertEqual(self.collect('AWS-BAK-002', self.page([row])), [row])
        self.assertIn('--no-include-deleted', self.operations[-1])
        with self.assertRaises(CollectionError):
            self.collect('AWS-BAK-002', self.page([{**row, 'BackupPlanId': 'different'}]))

    def test_owned_resource_shares(self):
        row = {'ResourceShareArn': f'arn:aws:ram:{REGION}:{ACCOUNT}:resource-share/abc', 'OwningAccountId': ACCOUNT,
               'AllowExternalPrincipals': False, 'Status': 'ACTIVE'}
        self.assertEqual(self.collect('AWS-INT-001', self.page([row])), [row])
        cmd = self.operations[-1]
        self.assertEqual(cmd[cmd.index('--resource-owner') + 1], 'SELF')
        for bad in [{**row, 'OwningAccountId': '999999999999'}, {**row, 'AllowExternalPrincipals': 'false'},
                    {**row, 'ResourceShareArn': row['ResourceShareArn'].replace(REGION, 'us-east-1')}]:
            with self.assertRaises(CollectionError):
                self.collect('AWS-INT-001', self.page([bad]))

if __name__ == '__main__':
    unittest.main()
