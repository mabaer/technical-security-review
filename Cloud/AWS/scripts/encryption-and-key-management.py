# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

def arn_rows(s, service, operation, expression, id_field, required, resource_type):
    rows = s.list_rows(service, operation, expression, id_field=id_field, required=required)
    delimiter = "/" if service == "kms" else ":"
    prefix = f"arn:aws:{service}:{s.region}:{s.account}:{resource_type}{delimiter}"
    if any(not row[id_field].startswith(prefix) or len(row[id_field]) == len(prefix) for row in rows):
        raise CollectionError("Out-of-scope resource ARN")
    return rows

CHECKS = {
    'AWS-ENC-001': Check('EBS Default Encryption Configuration', 'Opt-in', 'Region',
        lambda s: s.read('ec2', 'get-ebs-encryption-by-default', '{EbsEncryptionByDefault:EbsEncryptionByDefault}', required=('EbsEncryptionByDefault',))),
    'AWS-ENC-002': Check('EBS Default KMS Key Reference', 'Opt-in', 'Region',
        lambda s: s.read('ec2', 'get-ebs-default-kms-key-id', '{KmsKeyId:KmsKeyId}', required=('KmsKeyId',))),
    'AWS-ENC-003': Check('EBS Volume Encryption Inventory', 'Opt-in', 'Region',
        lambda s: s.list_rows('ec2', 'describe-volumes', 'Volumes[].{VolumeId:VolumeId,Encrypted:Encrypted,KmsKeyId:KmsKeyId,State:State}', id_field='VolumeId', required=('VolumeId', 'Encrypted'))),
    'AWS-ENC-004': Check('KMS Key Identifier Inventory', 'Opt-in', 'Region',
        lambda s: arn_rows(s, 'kms', 'list-keys', 'Keys[].{KeyId:KeyId,KeyArn:KeyArn}', 'KeyArn', ('KeyId', 'KeyArn'), 'key')),
    'AWS-ENC-005': Check('RDS Instance Storage Encryption', 'Opt-in', 'Region',
        lambda s: arn_rows(s, 'rds', 'describe-db-instances', 'DBInstances[].{DBInstanceArn:DBInstanceArn,Engine:Engine,DBClusterIdentifier:DBClusterIdentifier,StorageEncrypted:StorageEncrypted,KmsKeyId:KmsKeyId}', 'DBInstanceArn', ('DBInstanceArn', 'Engine', 'StorageEncrypted'), 'db')),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
