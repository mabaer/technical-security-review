# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

BASELINE_QUERY = 'BaselineIdentities[].{BaselineId:BaselineId,OperatingSystem:OperatingSystem,DefaultBaseline:DefaultBaseline}'

import re

def baselines(s):
    rows = s.list_rows('ssm', 'describe-patch-baselines', BASELINE_QUERY,
        args=('--filters', 'Key=OWNER,Values=Self'), id_field='BaselineId',
        required=('BaselineId', 'OperatingSystem', 'DefaultBaseline'))
    prefix = f'arn:aws:ssm:{s.region}:{s.account}:patchbaseline/'
    for row in rows:
        ident = row['BaselineId']
        local_id = ident[len(prefix):] if ident.startswith(prefix) else ident
        if not re.fullmatch(r'pb-[0-9a-f]+', local_id):
            raise CollectionError('Out-of-scope or invalid patch baseline identifier')
    return rows

CHECKS = {
    'AWS-PAT-001': Check('Customer-Owned Patch Baseline Inventory', 'Opt-in', 'Region',
        baselines),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
