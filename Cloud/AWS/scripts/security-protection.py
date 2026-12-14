# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

HUB_QUERY = '{HubArn:HubArn,SubscribedAt:SubscribedAt,AutoEnableControls:AutoEnableControls,ControlFindingGenerator:ControlFindingGenerator}'

def hub_configuration(s):
    result = s.read('securityhub', 'describe-hub', HUB_QUERY, required=('HubArn', 'AutoEnableControls'))
    if result['HubArn'] != f'arn:aws:securityhub:{s.region}:{s.account}:hub/default' or not isinstance(result['AutoEnableControls'], bool):
        raise CollectionError('Out-of-scope or invalid Security Hub CSPM configuration')
    return result

CHECKS = {
    'AWS-PRO-001': Check('Security Hub CSPM Subscription Configuration', 'Opt-in', 'Region',
        hub_configuration),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
