# SAP Security Review

Configuration evidence collection for authorized SAP assessments. The application and database layers are separate review targets with separate identities, access models and collection methods.

| Platform | Documentation | Checks | Automation | Validation |
| --- | --- | ---: | --- | --- |
| SAP AS ABAP | [ABAP](ABAP/README.md) | 129 | Manual-only | [Static review; live validation pending](ABAP/VALIDATION.md) |
| SAP HANA | [HANA](HANA/README.md) | 125 | 27 default, 39 opt-in, 59 manual | [Static review and offline tests; native validation pending](HANA/VALIDATION.md) |
| **Total** | | **254** | **66 automated, 188 manual** | |

AS ABAP uses existing authorized SAP GUI display procedures and owner evidence. HANA uses standalone SQL, an optional native-driver collector and owner evidence. An ABAP client is not a HANA tenant. Authorization to review one platform, system, database, client, host or landscape does not imply authorization to review the other. There is no combined SAP collector and no automatic traversal between layers.

See the platform READMEs for release baselines, scope and prerequisites. Cross-layer correlations (for example database communication encryption, patch dependencies, logging, backups and recovery) should use separately authorized evidence. AS Java and SAP HANA Cloud are outside the initial scope.
