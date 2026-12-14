# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

REPO_QUERY = 'repositories[].{RepositoryArn:repositoryArn,RegistryId:registryId,ImageTagMutability:imageTagMutability,EncryptionType:encryptionConfiguration.encryptionType,ScanOnPush:imageScanningConfiguration.scanOnPush}'
SCAN_QUERY = '{RegistryId:registryId,ScanType:scanningConfiguration.scanType,ScanFrequencies:scanningConfiguration.rules[].scanFrequency}'

def repositories(s):
    rows = s.list_rows('ecr', 'describe-repositories', REPO_QUERY,
        args=('--registry-id', s.account), id_field='RepositoryArn',
        required=('RepositoryArn', 'RegistryId', 'ImageTagMutability'))
    prefix = f'arn:aws:ecr:{s.region}:{s.account}:repository/'
    if any(row['RegistryId'] != s.account or not row['RepositoryArn'].startswith(prefix)
           or len(row['RepositoryArn']) == len(prefix) for row in rows):
        raise CollectionError('Out-of-scope ECR repository')
    return rows

def scanning(s):
    result = s.read('ecr', 'get-registry-scanning-configuration', SCAN_QUERY,
        required=('RegistryId', 'ScanType'))
    if result['RegistryId'] != s.account:
        raise CollectionError('Out-of-account ECR registry')
    return result

CHECKS = {
    'AWS-SUP-001': Check('ECR Repository Integrity Configuration', 'Opt-in', 'Region',
        repositories),
    'AWS-SUP-002': Check('ECR Registry Scanning Configuration', 'Opt-in', 'Region',
        scanning),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
