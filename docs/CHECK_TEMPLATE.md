# Lightweight check template

Status: v0.2. Add a section to the relevant platform domain document. Documentation is sufficient; automation is optional. Use English and a stable check ID. Inherit common prerequisites, evidence handling and validation from the platform README.

## Copyable template

~~~markdown
## PLATFORM-DOMAIN-000 — Check Title

Short description of what the check retrieves or inspects.

```text
Standalone command, manual procedure or exact script invocation
```

**Notes:** Relevant limitations, privileges, applicability or operational impact.

**References:** [Official documentation](URL)
~~~

Only the heading, short description and command/procedure are mandatory for ordinary checks. Omit empty Notes and References. Use the appropriate code fence language. A complex check may point to a specific script and check ID rather than duplicating its internals. GUI steps are valid too.

Document important exceptions: elevated privileges, scope expansion, sensitive evidence, local writes, high resource cost, unsupported roles or versions, and non-obvious interpretation limits. Mark opt-in checks explicitly; mark manual-only checks when no automated implementation exists. Default mode is implicit only for ordinary automated checks. Never silently execute a documentation-only check.

Prefer official references when available. Do not assign security verdicts or invent compatibility claims. Use the [extended test template](EXTENDED_TEST_TEMPLATE.md) for complex procedures that require explicit preconditions or safety constraints; behavioral testing remains outside TSR.
