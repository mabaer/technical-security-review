# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

CHECKS = {
    'AWS-ACL-001': Check('S3 Account Block Public Access', 'Opt-in', 'Account',
        lambda s: s.read('s3control', 'get-public-access-block', 'PublicAccessBlockConfiguration.{BlockPublicAcls:BlockPublicAcls,IgnorePublicAcls:IgnorePublicAcls,BlockPublicPolicy:BlockPublicPolicy,RestrictPublicBuckets:RestrictPublicBuckets}', args=("--account-id", s.account), required=('BlockPublicAcls', 'IgnorePublicAcls', 'BlockPublicPolicy', 'RestrictPublicBuckets'))),
    'AWS-ACL-002': Check('EBS Snapshot Block Public Access', 'Opt-in', 'Region',
        lambda s: s.read('ec2', 'get-snapshot-block-public-access-state', '{State:State}', required=('State',))),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
