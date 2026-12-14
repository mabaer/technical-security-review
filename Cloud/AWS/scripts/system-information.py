# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

def region_status(s):
    result = s.read("account", "get-region-opt-status", "{RegionName:RegionName,RegionOptStatus:RegionOptStatus}",
                    args=("--region-name", s.region), required=("RegionName", "RegionOptStatus"))
    if result["RegionName"] != s.region:
        raise CollectionError("Returned region does not match approved region")
    return result


CHECKS = {
    'AWS-SYS-001': Check('Current Caller Identity', 'Default', 'Connection',
        lambda s: {"Account": s.identity["Account"], "Arn": s.identity["Arn"]}),
    'AWS-SYS-002': Check('Selected Region Opt-In Status', 'Default', 'Account',
        region_status),
    'AWS-SYS-003': Check('IAM Entity Count Summary', 'Default', 'Account',
        lambda s: s.read("iam", "get-account-summary", 'SummaryMap.{Users:Users,Groups:Groups,Roles:Roles,Policies:Policies,InstanceProfiles:InstanceProfiles}', required=("Users", "Groups", "Roles", "Policies", "InstanceProfiles"))),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
