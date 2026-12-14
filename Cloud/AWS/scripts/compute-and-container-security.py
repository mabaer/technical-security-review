# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

INSTANCE_QUERY = 'Reservations[].{ReservationId:ReservationId,OwnerId:OwnerId,Instances:Instances[].{InstanceId:InstanceId,State:State.Name,HttpTokens:MetadataOptions.HttpTokens,HttpEndpoint:MetadataOptions.HttpEndpoint,HttpPutResponseHopLimit:MetadataOptions.HttpPutResponseHopLimit,InstanceMetadataTags:MetadataOptions.InstanceMetadataTags,MetadataState:MetadataOptions.State}}'
ECS_QUERY = 'clusterArns[].{ClusterArn:@}'

def instances(s):
    rows = s.list_rows('ec2', 'describe-instances', INSTANCE_QUERY,
        id_field='ReservationId', required=('ReservationId', 'OwnerId', 'Instances'))
    seen = set()
    for row in rows:
        if row['OwnerId'] != s.account or not isinstance(row['Instances'], list):
            raise CollectionError('Out-of-account or invalid EC2 reservation')
        for instance in row['Instances']:
            if not isinstance(instance, dict):
                raise CollectionError('Invalid EC2 instance row')
            ident = instance.get('InstanceId')
            if not isinstance(ident, str) or not ident.startswith('i-') or ident in seen:
                raise CollectionError('Missing or duplicate EC2 instance ID')
            seen.add(ident)
    return rows

def ecs_clusters(s):
    rows = s.list_rows('ecs', 'list-clusters', ECS_QUERY, id_field='ClusterArn', required=('ClusterArn',))
    prefix = f'arn:aws:ecs:{s.region}:{s.account}:cluster/'
    if any(not row['ClusterArn'].startswith(prefix) or len(row['ClusterArn']) == len(prefix) for row in rows):
        raise CollectionError('Out-of-scope ECS cluster ARN')
    return rows

CHECKS = {
    'AWS-SVC-001': Check('EC2 Account-Level Instance Metadata Defaults', 'Opt-in', 'Region',
        lambda s: s.read('ec2', 'get-instance-metadata-defaults', 'AccountLevel.{HttpTokens:HttpTokens,HttpPutResponseHopLimit:HttpPutResponseHopLimit,HttpEndpoint:HttpEndpoint,InstanceMetadataTags:InstanceMetadataTags,ManagedBy:ManagedBy,HttpTokensEnforced:HttpTokensEnforced}', required=('HttpTokens', 'HttpEndpoint'))),
    'AWS-SVC-002': Check('EC2 Instance Metadata Configuration', 'Opt-in', 'Region',
        instances),
    'AWS-SVC-003': Check('EKS Cluster Inventory', 'Opt-in', 'Region',
        lambda s: s.list_rows('eks', 'list-clusters', 'clusters[].{ClusterName:@}', id_field='ClusterName', required=('ClusterName',))),
    'AWS-SVC-004': Check('ECS Cluster Inventory', 'Opt-in', 'Region',
        ecs_clusters),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
