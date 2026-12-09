# File System Security

Targeted local metadata and ACL collection only. Use native-architecture Windows PowerShell 5.1 on an authorized system; see the [Windows README](../README.md). Draft; runtime validation pending. Evidence can disclose internal paths and identities; protect it outside the repository. No file contents, recursive scan, test writes or permission changes.

The automated script requires `-Path` (one absolute drive-letter path on a fixed local drive). It rejects UNC paths, alternate streams, relative paths and detected reparse points at each component. Use a known, stable local path, not aliases, substituted drives, or an actively changing/untrusted directory tree. Path checks are not race-proof; do not use them as a security boundary. Manual commands below require the same scope precautions. Native filesystem/ACL access may generate audit events or update access metadata.

```powershell
.\Windows\scripts\file-system-security.ps1 -Path 'C:\ProgramData'
```

This runs only WIN-FS-001 and WIN-FS-003. A platform-wide collector must skip this module unless explicitly supplied with a path; it must never assume the system drive is an approved target.

## WIN-FS-001 — File & Directory Ownership and DACL

Retrieve owner/group SIDs, inheritance protection, DACL rules (including allow/deny and inherited entries) and owner/group/DACL SDDL for one file or directory.

```powershell
.\Windows\scripts\file-system-security.ps1 -CheckId WIN-FS-001 -Path 'C:\ProgramData'
```

For a quick manual review of one known local object:

```powershell
Get-Acl -LiteralPath 'C:\ProgramData' -ErrorAction Stop |
    Select-Object Owner, Group, AreAccessRulesProtected, Access, Sddl
```

**Notes:** Replace the example path. The automated variant uses SIDs rather than resolving account names and omits the SACL. Requires descriptor read access. DACL entries are not effective access; consider group membership, denies, privileges, share permissions, and other controls separately. Raw SDDL preserves descriptor information beyond the projected rule list, including special ACEs; do not assume the projection is exhaustive. Manual name resolution may consult domain infrastructure; use the script for local SID-based collection.

**References:** [Get-Acl](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.security/get-acl)

## WIN-FS-002 — Immediate Child Object Permissions

Collect owner and DACL evidence for a bounded set of immediate children of an explicitly selected directory.

```powershell
.\Windows\scripts\file-system-security.ps1 -CheckId WIN-FS-002 -Path 'C:\ProgramData' -MaxChildren 50
```

**Notes:** Opt-in. Default limit 100; allowed range 1–500. No recursion. Includes hidden objects visible to the enumerator; detected reparse points are skipped and reported. Enumeration order is provider-dependent, not a representative sample. An enumeration summary reports truncation; inaccessible children are reported separately. Empty directories are valid. Do not select very busy directories or untrusted, concurrently modified trees. No file contents are opened for analysis.

**References:** [Get-Acl](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.security/get-acl), [Reparse points](https://learn.microsoft.com/en-us/windows/win32/fileio/reparse-points)

## WIN-FS-003 — File & Directory Attributes

Retrieve metadata including encrypted, compressed and read-only flags for a specific local object.

```powershell
.\Windows\scripts\file-system-security.ps1 -CheckId WIN-FS-003 -Path 'C:\ProgramData'
```

**Notes:** An encrypted attribute reflects filesystem encryption metadata, not BitLocker coverage; a directory flag does not establish that every child is encrypted. Read-only is not an access-control boundary. No file contents are read.

**References:** [File attribute constants](https://learn.microsoft.com/en-us/windows/win32/fileio/file-attribute-constants)

## WIN-FS-004 — File System Auditing (SACL)

Inspect audit rules on one authorized local file or directory.

```powershell
Get-Acl -LiteralPath 'C:\ProgramData' -Audit -ErrorAction Stop |
    Select-Object Path, Audit, AreAuditRulesProtected
```

**Notes:** Manual only. Replace the path; requires appropriate SACL read access and security privilege (often authorized elevation). Do not enable auditing or alter privileges to obtain evidence. Correlate with Advanced Audit Policy (WIN-LOG-001); configured audit rules alone do not prove event generation. Sensitive identity metadata may be returned.

**References:** [Get-Acl](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.security/get-acl)

## WIN-FS-005 — Effective File System Access

For one authorized file/directory and identity, open Properties > Security > Advanced > Effective Access, select the identity and view the calculated permissions without saving changes.

**Notes:** Manual only. Identity lookup may contact domain infrastructure; use only with explicit authorization or review existing evidence offline. Calculations may omit some share, conditional, privilege or runtime restrictions. Do not validate by attempting writes, changing permissions or impersonating the identity.

## WIN-FS-006 — Security-Relevant Directory Permissions

Identify exact relevant directories from the assessment scope, then inspect each independently with WIN-FS-001. Examples include application installation/configuration directories, service executable parent directories, approved shared folder backing paths and PATH directories. Review service/task metadata in the Services & Features module first where relevant.

```powershell
.\Windows\scripts\file-system-security.ps1 -CheckId WIN-FS-001 -Path 'C:\Program Files\ExampleApplication'
```

**Notes:** Manual only; replace the example with one known local directory. Do not automatically execute paths extracted from service arguments or expand untrusted paths. Evaluate ownership, inheritance and write/control rights in the context of the application's intended access. No recursive system-drive scan.

## WIN-FS-007 — ACL Structure Verification

Check one local object's ACL for noncanonical entries or inconsistent ACL lengths.

```powershell
icacls.exe 'C:\ProgramData' /verify
if ($LASTEXITCODE -ne 0) { throw 'ACL verification reported a failure; review native output.' }
```

**Notes:** Manual only. Replace the path with one exact authorized non-reparse local object; do not use wildcards or `/T`. Do not use modifying options such as `/reset`, `/grant` or `/setowner`. Verification is structural, not a security verdict.

**References:** [icacls](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/icacls)
