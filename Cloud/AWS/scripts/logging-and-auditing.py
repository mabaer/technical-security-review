# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

TRAIL_QUERY = '{Rows:trailList[].{IsOrganizationTrail:IsOrganizationTrail,TrailARN:TrailARN,HomeRegion:HomeRegion,IsMultiRegionTrail:IsMultiRegionTrail,IncludeGlobalServiceEvents:IncludeGlobalServiceEvents,LogFileValidationEnabled:LogFileValidationEnabled,KmsKeyId:KmsKeyId}}'

def trail_inventory(s):
    result = s.read('cloudtrail', 'describe-trails', TRAIL_QUERY, args=('--no-include-shadow-trails',), required=('Rows',))
    rows = result['Rows']
    if not isinstance(rows, list):
        raise CollectionError('Invalid trail inventory')
    seen = set()
    local = []
    prefix = f'arn:aws:cloudtrail:{s.region}:{s.account}:trail/'
    for row in rows:
        if not isinstance(row, dict):
            raise CollectionError('Invalid trail row')
        if not isinstance(row.get('IsOrganizationTrail'), bool):
            raise CollectionError('Missing organization trail classification')
        if row['IsOrganizationTrail']:
            continue
        arn = row.get('TrailARN')
        if not isinstance(arn, str) or not arn.startswith(prefix) or len(arn) == len(prefix) or arn in seen or row.get('HomeRegion') != s.region:
            raise CollectionError('Out-of-scope or duplicate trail')
        if any(not isinstance(row.get(k), bool) for k in ('IsMultiRegionTrail', 'IncludeGlobalServiceEvents', 'LogFileValidationEnabled')):
            raise CollectionError('Missing trail configuration fields')
        seen.add(arn)
        local.append(row)
    return local

CHECKS = {
    'AWS-LOG-001': Check('Local CloudTrail Configuration Inventory', 'Opt-in', 'Region',
        trail_inventory),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
