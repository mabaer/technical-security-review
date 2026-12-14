# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

def owned_rows(s, operation, expression, id_field, required):
    rows = s.list_rows("ec2", operation, expression,
        args=("--filters", "Name=owner-id,Values=" + s.account),
        id_field=id_field, required=required)
    if any(row["OwnerId"] != s.account for row in rows):
        raise CollectionError("Out-of-account EC2 inventory row")
    return rows

CHECKS = {
    'AWS-NET-001': Check('VPC Ownership and Inventory', 'Opt-in', 'Region',
        lambda s: owned_rows(s, 'describe-vpcs', 'Vpcs[].{VpcId:VpcId,OwnerId:OwnerId,State:State,IsDefault:IsDefault}', 'VpcId', ('VpcId', 'OwnerId', 'IsDefault'))),
    'AWS-NET-002': Check('Subnet Address Assignment Configuration', 'Opt-in', 'Region',
        lambda s: owned_rows(s, 'describe-subnets', 'Subnets[].{SubnetId:SubnetId,OwnerId:OwnerId,VpcId:VpcId,MapPublicIpOnLaunch:MapPublicIpOnLaunch,AssignIpv6AddressOnCreation:AssignIpv6AddressOnCreation}', 'SubnetId', ('SubnetId', 'OwnerId', 'VpcId', 'MapPublicIpOnLaunch', 'AssignIpv6AddressOnCreation'))),
    'AWS-NET-003': Check('Security Group Inventory', 'Opt-in', 'Region',
        lambda s: owned_rows(s, 'describe-security-groups', 'SecurityGroups[].{GroupId:GroupId,OwnerId:OwnerId,VpcId:VpcId,GroupName:GroupName}', 'GroupId', ('GroupId', 'OwnerId', 'VpcId'))),
    'AWS-NET-004': Check('Network ACL Inventory', 'Opt-in', 'Region',
        lambda s: owned_rows(s, 'describe-network-acls', 'NetworkAcls[].{NetworkAclId:NetworkAclId,OwnerId:OwnerId,VpcId:VpcId,IsDefault:IsDefault}', 'NetworkAclId', ('NetworkAclId', 'OwnerId', 'VpcId', 'IsDefault'))),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
