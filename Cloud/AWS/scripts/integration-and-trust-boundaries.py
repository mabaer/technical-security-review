# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

SHARE_QUERY = 'resourceShares[].{ResourceShareArn:resourceShareArn,OwningAccountId:owningAccountId,AllowExternalPrincipals:allowExternalPrincipals,Status:status}'

def shares(s):
    rows = s.list_rows('ram', 'get-resource-shares', SHARE_QUERY, args=('--resource-owner', 'SELF'), id_field='ResourceShareArn', required=('ResourceShareArn', 'OwningAccountId', 'AllowExternalPrincipals', 'Status'))
    prefix = f'arn:aws:ram:{s.region}:{s.account}:resource-share/'
    if any(not r['ResourceShareArn'].startswith(prefix) or len(r['ResourceShareArn']) == len(prefix) or r['OwningAccountId'] != s.account or not isinstance(r['AllowExternalPrincipals'], bool) for r in rows):
        raise CollectionError('Out-of-scope or invalid resource share')
    return rows

CHECKS = {
    'AWS-INT-001': Check('Account-Owned Resource Share Inventory', 'Opt-in', 'Region',
        shares),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
