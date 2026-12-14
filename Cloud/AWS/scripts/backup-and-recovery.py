# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

VAULT_QUERY = 'BackupVaultList[].{BackupVaultArn:BackupVaultArn,VaultType:VaultType,VaultState:VaultState,Locked:Locked,LockDate:LockDate,MinRetentionDays:MinRetentionDays,MaxRetentionDays:MaxRetentionDays,NumberOfRecoveryPoints:NumberOfRecoveryPoints,EncryptionKeyArn:EncryptionKeyArn}'
PLAN_QUERY = 'BackupPlansList[].{BackupPlanArn:BackupPlanArn,BackupPlanId:BackupPlanId,VersionId:VersionId,LastExecutionDate:LastExecutionDate}'

def vaults(s):
    rows = s.list_rows('backup', 'list-backup-vaults', VAULT_QUERY, id_field='BackupVaultArn', required=('BackupVaultArn',))
    prefix = f'arn:aws:backup:{s.region}:{s.account}:backup-vault:'
    if any(not r['BackupVaultArn'].startswith(prefix) or len(r['BackupVaultArn']) == len(prefix) for r in rows):
        raise CollectionError('Out-of-scope backup vault ARN')
    return rows

def plans(s):
    rows = s.list_rows('backup', 'list-backup-plans', PLAN_QUERY, args=('--no-include-deleted',), id_field='BackupPlanArn', required=('BackupPlanArn', 'BackupPlanId'))
    prefix = f'arn:aws:backup:{s.region}:{s.account}:plan:'
    for r in rows:
        if not isinstance(r['BackupPlanId'], str) or not r['BackupPlanId'] or r['BackupPlanArn'] != prefix + r['BackupPlanId']:
            raise CollectionError('Out-of-scope or invalid backup plan ARN')
    return rows

CHECKS = {
    'AWS-BAK-001': Check('Backup Vault Protection Metadata', 'Opt-in', 'Region',
        vaults),
    'AWS-BAK-002': Check('Active Backup Plan Inventory', 'Opt-in', 'Region',
        plans),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
