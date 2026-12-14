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
MODULES = ['compute-and-container-security', 'applications-and-workload-identities',
           'supply-chain-and-component-integrity', 'patch-and-update-management']
CHECKS = {k: v for name in MODULES for k, v in importlib.import_module(name).CHECKS.items()}

class WorkloadTests(unittest.TestCase):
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
        self.assertEqual(len(CHECKS), 8)
        self.assertTrue(all(c.mode == 'Opt-in' and c.scope == 'Region' for c in CHECKS.values()))

    def test_imds_defaults(self):
        result = {'HttpTokens': 'optional', 'HttpEndpoint': 'disabled', 'HttpTokensEnforced': None}
        self.assertEqual(self.collect('AWS-SVC-001', result), result)
        with self.assertRaises(CollectionError):
            self.collect('AWS-SVC-001', {'HttpEndpoint': 'enabled'})

    def test_reservations(self):
        instance = {'InstanceId': 'i-123', 'HttpTokens': 'optional'}
        row = {'ReservationId': 'r-1', 'OwnerId': ACCOUNT, 'Instances': [instance]}
        self.assertEqual(self.collect('AWS-SVC-002', self.page([row])), [row])
        for invalid in [{**row, 'OwnerId': '999999999999'}, {**row, 'Instances': [instance, instance]}, {**row, 'Instances': 'invalid'}]:
            with self.assertRaises(CollectionError):
                self.collect('AWS-SVC-002', self.page([invalid]))
        with self.assertRaises(CollectionError):
            self.collect('AWS-SVC-002', self.page([row], 'resume'), self.page([{**row, 'ReservationId': 'r-2'}]))

    def test_cluster_inventories(self):
        eks = {'ClusterName': 'approved'}
        self.assertEqual(self.collect('AWS-SVC-003', self.page([eks])), [eks])
        self.assertNotIn('--include', self.operations[-1])
        ecs = {'ClusterArn': f'arn:aws:ecs:{REGION}:{ACCOUNT}:cluster/example'}
        self.assertEqual(self.collect('AWS-SVC-004', self.page([ecs])), [ecs])
        for bad in [ecs['ClusterArn'].replace(REGION, 'us-east-1'), ecs['ClusterArn'].replace(ACCOUNT, '999999999999')]:
            with self.assertRaises(CollectionError):
                self.collect('AWS-SVC-004', self.page([{'ClusterArn': bad}]))

    def test_profile_binding(self):
        row = {'AssociationId': 'iip-assoc-1', 'InstanceId': 'i-1', 'ProfileArn': f'arn:aws:iam::{ACCOUNT}:instance-profile/example', 'State': 'associating'}
        self.assertEqual(self.collect('AWS-APP-001', self.page([row])), [row])
        for bad in [row['ProfileArn'].replace(ACCOUNT, '999999999999'), 'arn:aws:iam::'+ACCOUNT+':role/example', 42]:
            with self.assertRaises(CollectionError):
                self.collect('AWS-APP-001', self.page([{**row, 'ProfileArn': bad}]))

    def test_repository_and_scan_scope(self):
        row = {'RepositoryArn': f'arn:aws:ecr:{REGION}:{ACCOUNT}:repository/example', 'RegistryId': ACCOUNT, 'ImageTagMutability': 'MUTABLE', 'ScanOnPush': False}
        self.assertEqual(self.collect('AWS-SUP-001', self.page([row])), [row])
        cmd = self.operations[-1]
        self.assertEqual(cmd[cmd.index('--registry-id')+1], ACCOUNT)
        for bad in [{**row, 'RegistryId': '999999999999'}, {**row, 'RepositoryArn': row['RepositoryArn'].replace(REGION, 'us-east-1')}]:
            with self.assertRaises(CollectionError):
                self.collect('AWS-SUP-001', self.page([bad]))
        result = {'RegistryId': ACCOUNT, 'ScanType': 'BASIC', 'ScanFrequencies': []}
        self.assertEqual(self.collect('AWS-SUP-002', result), result)
        with self.assertRaises(CollectionError):
            self.collect('AWS-SUP-002', {**result, 'RegistryId': '999999999999'})

    def test_patch_baselines(self):
        row = {'BaselineId': 'pb-123abc', 'OperatingSystem': 'WINDOWS', 'DefaultBaseline': False}
        self.assertEqual(self.collect('AWS-PAT-001', self.page([row])), [row])
        self.assertIn('Key=OWNER,Values=Self', self.operations[-1])
        arn = f'arn:aws:ssm:{REGION}:{ACCOUNT}:patchbaseline/pb-123abc'
        self.assertEqual(self.collect('AWS-PAT-001', self.page([{**row, 'BaselineId': arn}])), [{**row, 'BaselineId': arn}])
        with self.assertRaises(CollectionError):
            self.collect('AWS-PAT-001', self.page([{**row, 'BaselineId': arn.replace(ACCOUNT, '999999999999')}]))

if __name__ == '__main__':
    unittest.main()
