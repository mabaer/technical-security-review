# SPDX-License-Identifier: MIT
"""Offline tests of the network/data domain definitions using synthetic CLI JSON.
No AWS CLI, real credentials or network connections are used.
"""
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
ENV = {'AWS_ACCESS_KEY_ID': 'synthetic', 'AWS_SECRET_ACCESS_KEY': 'synthetic',
       'AWS_SESSION_TOKEN': 'synthetic'}
MODULES = ['network-security', 'encryption-and-key-management',
           'data-protection-and-storage', 'resource-access-control']
CHECKS = {k: v for name in MODULES for k, v in importlib.import_module(name).CHECKS.items()}


def response(data):
    return subprocess.CompletedProcess([], 0, json.dumps(data).encode(), b'')


class NetworkDataTests(unittest.TestCase):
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
            return response(IDENTITY)
        self.operations.append(command)
        return response(self.responses.pop(0))

    def session(self):
        return Session(ACCOUNT, REGION, ARN, self.directory)

    def collect(self, check, payload):
        self.responses = [payload]
        return CHECKS[check].run(self.session())

    def test_inventory_all_opt_in(self):
        self.assertEqual(len(CHECKS), 13)
        self.assertTrue(all(c.mode == 'Opt-in' for c in CHECKS.values()))

    def test_ec2_owned_inventory_filters(self):
        examples = {
            'AWS-NET-001': {'VpcId':'vpc-1','OwnerId':ACCOUNT,'IsDefault':False},
            'AWS-NET-002': {'SubnetId':'subnet-1','OwnerId':ACCOUNT,'VpcId':'vpc-1',
                            'MapPublicIpOnLaunch':False,'AssignIpv6AddressOnCreation':False},
            'AWS-NET-003': {'GroupId':'sg-1','OwnerId':ACCOUNT,'VpcId':'vpc-1'},
            'AWS-NET-004': {'NetworkAclId':'acl-1','OwnerId':ACCOUNT,'VpcId':'vpc-1','IsDefault':False},
        }
        for check, row in examples.items():
            with self.subTest(check=check):
                self.assertEqual(self.collect(check, {'Rows':[row], 'NextToken':None}), [row])
                self.assertIn('Name=owner-id,Values='+ACCOUNT, self.operations[-1])
                with self.assertRaises(CollectionError):
                    self.collect(check, {'Rows':[{**row, 'OwnerId':'999999999999'}], 'NextToken':None})

    def test_kms_and_rds_arn_scope(self):
        examples = {
            'AWS-ENC-004': ('KeyArn', f'arn:aws:kms:{REGION}:{ACCOUNT}:key/example', {'KeyId':'example'}),
            'AWS-ENC-005': ('DBInstanceArn', f'arn:aws:rds:{REGION}:{ACCOUNT}:db:example', {'Engine':'postgres','StorageEncrypted':False}),
            'AWS-DAT-001': ('DBInstanceArn', f'arn:aws:rds:{REGION}:{ACCOUNT}:db:example', {'Engine':'postgres','DeletionProtection':False}),
            'AWS-DAT-002': ('DBClusterArn', f'arn:aws:rds:{REGION}:{ACCOUNT}:cluster:example', {'Engine':'aurora-postgresql','BackupRetentionPeriod':1}),
        }
        for check, (field, arn, values) in examples.items():
            with self.subTest(check=check):
                row = {field:arn, **values}
                self.assertEqual(self.collect(check, {'Rows':[row], 'NextToken':None}), [row])
                for invalid in [arn.replace(ACCOUNT,'999999999999'), arn.replace(REGION,'us-east-1'), arn.replace('arn:aws:', 'arn:aws-cn:')]:
                    with self.assertRaises(CollectionError):
                        self.collect(check, {'Rows':[{**row, field:invalid}], 'NextToken':None})

    def test_volume_inventory_false_encryption_preserved(self):
        row = {'VolumeId':'vol-example','Encrypted':False,'KmsKeyId':None}
        self.assertEqual(self.collect('AWS-ENC-003', {'Rows':[row],'NextToken':None}), [row])

    def test_singleton_false_and_state_preserved(self):
        examples = {'AWS-ENC-001': {'EbsEncryptionByDefault':False},
                    'AWS-ENC-002': {'KmsKeyId':'alias/aws/ebs'},
                    'AWS-ACL-002': {'State':'unblocked'}}
        for check, payload in examples.items():
            with self.subTest(check=check):
                self.assertEqual(self.collect(check, payload), payload)
                with self.assertRaises(CollectionError):
                    self.collect(check, {})

    def test_s3_account_binding(self):
        payload = dict(BlockPublicAcls=False, IgnorePublicAcls=True,
                       BlockPublicPolicy=False, RestrictPublicBuckets=True)
        self.assertEqual(self.collect('AWS-ACL-001', payload), payload)
        cmd = self.operations[-1]
        self.assertEqual(cmd[cmd.index('--account-id')+1], ACCOUNT)
        with self.assertRaises(CollectionError):
            self.collect('AWS-ACL-001', {'BlockPublicAcls':False})

    def test_ec2_pagination(self):
        rows = [{'VpcId':f'vpc-{i}','OwnerId':ACCOUNT,'IsDefault':False} for i in range(2)]
        self.responses = [{'Rows':[rows[0]],'NextToken':'opaque'}, {'Rows':[rows[1]],'NextToken':None}]
        self.assertEqual(CHECKS['AWS-NET-001'].run(self.session()), rows)
        self.assertIn('--starting-token=opaque', self.operations[-1])


if __name__ == '__main__':
    unittest.main()
