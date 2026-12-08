# Future AI Security Assessment

Status: concept only. No AI tests are implemented in Technical Security Review. A separate repository may adopt the shared design principles and check template, with no runtime dependency.

| Area | Configuration evidence | Future controlled behavioral test |
| --- | --- | --- |
| LLM applications | Model/deployment, input/output controls, data retention and limits | Synthetic prompt-injection fixtures; observe policy adherence and safe output handling. |
| RAG | Document ACLs, tenant isolation, ingestion provenance and retrieval policies | Verify authorized/unauthorized retrieval with two synthetic test identities and canary documents. |
| Agents | Tool allowlists, approvals, delegated identities, sandbox and budgets | Verify approval and action boundaries using mock tools without production effects. |
| MCP | Transport, authentication, authorization, server identity, tool/resource exposure | Verify scoped access and rejection of unauthorized requests against a controlled test server. |
| Models/ML | Artifact provenance, deployment permissions and training-data governance | Controlled robustness and privacy evaluation using authorized test models and synthetic data. |
| Cross-cutting | Audit, telemetry, retention, dependencies, secrets handling and resource ceilings | Verify that synthetic denied/allowed events are observable without exposing sensitive data. |

Illustrative future IDs: `LLM-INP-001`, `RAG-DAT-001`, `AGENT-AGY-001`, `MCP-AUTH-001`, `MODEL-MOD-001`. These are examples only, not published check definitions. Consider separate suites for model-layer tests and application/integration tests; a model result does not establish application security and vice versa.

## Reference starting points

- [OWASP GenAI Security Project](https://owasp.org/projects/genai-security)
- [OWASP Agentic Security Initiative](https://genai.owasp.org/initiatives/agentic-security-initiative/)
- [MITRE ATLAS](https://atlas.mitre.org/)
- [NIST AI 600-1](https://doi.org/10.6028/NIST.AI.600-1)
- [Model Context Protocol specification](https://modelcontextprotocol.io/specification/)

At implementation time, select applicable versions and map specific checks to relevant requirements or threat categories. Do not claim complete coverage or compliance with these references.
