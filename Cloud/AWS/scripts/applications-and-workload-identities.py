# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

PROFILE_QUERY = 'IamInstanceProfileAssociations[].{AssociationId:AssociationId,InstanceId:InstanceId,ProfileArn:IamInstanceProfile.Arn,State:State}'

def profiles(s):
    rows = s.list_rows('ec2', 'describe-iam-instance-profile-associations', PROFILE_QUERY,
        id_field='AssociationId', required=('AssociationId', 'InstanceId', 'ProfileArn', 'State'))
    prefix = f'arn:aws:iam::{s.account}:instance-profile/'
    if any(not row['ProfileArn'].startswith(prefix) or len(row['ProfileArn']) == len(prefix) for row in rows
           if isinstance(row['ProfileArn'], str)) or any(not isinstance(row['ProfileArn'], str) for row in rows):
        raise CollectionError('Out-of-account or invalid instance profile ARN')
    return rows

CHECKS = {
    'AWS-APP-001': Check('EC2 Instance Profile Associations', 'Opt-in', 'Region',
        profiles),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
