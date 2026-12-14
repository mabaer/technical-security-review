# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

CHECKS = {
    'AWS-PRV-001': Check('IAM User Inventory', 'Opt-in', 'Account',
        lambda s: s.list_rows("iam", 'list-users', 'Users[].{Arn:Arn,UserName:UserName,CreateDate:CreateDate,PasswordLastUsed:PasswordLastUsed}', args=(), required=('Arn', 'UserName', 'CreateDate'), account_arn=True)),
    'AWS-PRV-002': Check('IAM Role Inventory', 'Opt-in', 'Account',
        lambda s: s.list_rows("iam", 'list-roles', 'Roles[].{Arn:Arn,RoleName:RoleName,CreateDate:CreateDate,MaxSessionDuration:MaxSessionDuration}', args=(), required=('Arn', 'RoleName', 'CreateDate'), account_arn=True)),
    'AWS-PRV-003': Check('IAM Group Inventory', 'Opt-in', 'Account',
        lambda s: s.list_rows("iam", 'list-groups', 'Groups[].{Arn:Arn,GroupName:GroupName,CreateDate:CreateDate}', args=(), required=('Arn', 'GroupName', 'CreateDate'), account_arn=True)),
    'AWS-PRV-004': Check('Customer-Managed IAM Policy Inventory', 'Opt-in', 'Account',
        lambda s: s.list_rows("iam", 'list-policies', 'Policies[].{Arn:Arn,PolicyName:PolicyName,DefaultVersionId:DefaultVersionId,AttachmentCount:AttachmentCount,PermissionsBoundaryUsageCount:PermissionsBoundaryUsageCount,UpdateDate:UpdateDate}', args=('--scope', 'Local'), required=('Arn', 'PolicyName', 'DefaultVersionId'), account_arn=True)),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
