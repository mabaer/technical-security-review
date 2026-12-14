# Cloud Security Review

Configuration evidence for authorized cloud workload and infrastructure assessments. Workload, tenant, account, subscription and resource boundaries are assessed separately.

| Platform | Documentation | Checks | Automation | Validation |
| --- | --- | ---: | --- | --- |
| Microsoft 365 | [Microsoft 365](Microsoft-365/README.md) | 103 | 6 default, 11 opt-in, 86 manual | [Static review; native validation pending](Microsoft-365/VALIDATION.md) |
| Microsoft Azure | [Azure](Azure/README.md) | 141 | 3 default, 51 opt-in, 87 manual | [Static review; native validation pending](Azure/VALIDATION.md) |
| AWS | [AWS](AWS/README.md) | 141 | 5 default, 30 opt-in, 106 manual | [Static review and offline tests; native validation pending](AWS/VALIDATION.md) |

Microsoft 365 covers workload security, including Exchange Online, Defender for Office 365, SharePoint, OneDrive, Teams and Purview. Automation is limited to verified Exchange sessions. Cloud identity configuration belongs to [Identity](../Identity/README.md). Azure covers subscription-scoped resource RBAC, governance and infrastructure security. AWS covers account-scoped IAM and governance, regional infrastructure, protection and recovery. Automation uses one verified account, exact principal and region; organization-wide and cross-account reviews require separate authorization. See the [repository overview](../README.md).
