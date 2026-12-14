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
    'AWS-DAT-001': Check('RDS Instance Deletion Protection and Retention', 'Opt-in', 'Region',
        lambda s: arn_rows(s, 'rds', 'describe-db-instances', 'DBInstances[].{DBInstanceArn:DBInstanceArn,Engine:Engine,DBClusterIdentifier:DBClusterIdentifier,DeletionProtection:DeletionProtection,BackupRetentionPeriod:BackupRetentionPeriod}', 'DBInstanceArn', ('DBInstanceArn', 'Engine'), 'db')),
    'AWS-DAT-002': Check('RDS Cluster Deletion Protection and Retention', 'Opt-in', 'Region',
        lambda s: arn_rows(s, 'rds', 'describe-db-clusters', 'DBClusters[].{DBClusterArn:DBClusterArn,Engine:Engine,DeletionProtection:DeletionProtection,BackupRetentionPeriod:BackupRetentionPeriod}', 'DBClusterArn', ('DBClusterArn', 'Engine'), 'cluster')),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
