# Identity Security Review

Configuration evidence collection for authorized identity security assessments. On-premises directory services and cloud identity have different administration, permission and scope models.

| Platform | Documentation | Checks | Automation | Validation |
| --- | --- | ---: | --- | --- |
| Active Directory (AD DS) | [Active Directory](Active-Directory/README.md) | 123 | 13 default, 30 opt-in, 80 manual | [Static review; native validation pending](Active-Directory/VALIDATION.md) |
| Microsoft Entra ID | [Microsoft Entra ID](Microsoft-Entra-ID/README.md) | 98 | 13 default, 17 opt-in, 68 manual | [Static review; native validation pending](Microsoft-Entra-ID/VALIDATION.md) |
| **Implemented total** | | **221** | **73 automated, 148 manual** | |

Active Directory uses native Windows PowerShell and RSAT with an individually approved DC and expected domain. Microsoft Entra ID uses Microsoft Graph v1.0 with a caller-established process-scoped session and explicit expected tenant GUID. Review Windows host-local controls in the [Windows platform](../Windows/README.md). Hybrid identity correlations require separately authorized evidence from each side. Authorization for an AD domain does not imply authorization for its forest, other domains, cloud tenant or infrastructure. There is no combined identity collector or automatic traversal between platforms.
