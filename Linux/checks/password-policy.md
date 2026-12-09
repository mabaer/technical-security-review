# Password Policy

Draft. Target: common Linux distributions; Bash 4+ for the optional script. Commands are local, read-only and use visible configuration only. Missing files or settings are not proof of disabled controls.

## LIN-PWD-001 — Password Aging Defaults

Retrieve configured password aging defaults for newly created local accounts.

```bash
awk '$1 ~ /^(PASS_MAX_DAYS|PASS_MIN_DAYS|PASS_WARN_AGE)$/ {print $1, $2}' /etc/login.defs
```

**Notes:** These defaults do not retroactively change existing accounts.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/login.defs.5.html)

## LIN-PWD-002 — Password Quality Configuration

Retrieve selected libpwquality settings from local drop-ins and the main configuration file.

```bash
bash Linux/scripts/password-policy.sh --check-id LIN-PWD-002
```

**Notes:** Run from the repository root. Inspect local /etc/security/pwquality.conf.d/*.conf in lexical order followed by /etc/security/pwquality.conf. Missing entries use version-specific defaults; PAM module arguments may override settings. Configuration does not establish enforcement. Positive credits can affect minlen semantics. Alternative/vendor configuration paths are outside this check.

**References:** [Documentation](https://github.com/libpwquality/libpwquality/blob/master/doc/man/pwquality.conf.5.pod)

## LIN-PWD-003 — Account Lockout Configuration

Retrieve selected pam_faillock policy settings.

```bash
bash Linux/scripts/password-policy.sh --check-id LIN-PWD-003
```

**Notes:** Run from the repository root. Inspects /etc/security/faillock.conf only. PAM arguments or alternative configuration files may override it. No authentication attempts or counter resets.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/faillock.conf.5.html)

## LIN-PWD-004 — Password History Configuration

Retrieve selected pam_pwhistory policy settings.

```bash
bash Linux/scripts/password-policy.sh --check-id LIN-PWD-004
```

**Notes:** Run from the repository root. Inspects /etc/security/pwhistory.conf only; older versions and PAM arguments may configure history differently. Does not read the password history store.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/pwhistory.conf.5.html)

## LIN-PWD-005 — Password Hash Algorithm Defaults

Retrieve configured password hashing defaults and cost parameters from login.defs.

```bash
awk '$1 ~ /^(ENCRYPT_METHOD|SHA_CRYPT_MIN_ROUNDS|SHA_CRYPT_MAX_ROUNDS|YESCRYPT_COST_FACTOR|MD5_CRYPT_ENAB)$/ {print $1, $2}' /etc/login.defs
```

**Notes:** PAM can select a different algorithm. This does not inspect existing password hashes or establish their algorithm.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/login.defs.5.html)

## LIN-PWD-006 — Password Policy for a Selected Local Account

Retrieve password and account expiration metadata for one explicitly selected local account.

```bash
chage -l -- exampleuser
```

**Notes:** Manual only. Replace exampleuser with an authorized local account. May require elevated privileges for other users. Does not report password strength, central directory policy or all account restrictions. May invoke normal account lookup through NSS.

**References:** [Documentation](https://man7.org/linux/man-pages/man1/chage.1.html)

## LIN-PWD-007 — Password Policy Enforcement in PAM

Inspect the PAM service stack for the relevant login or password-change workflow.

**Notes:** Manual only. Inspect the intended service file under /etc/pam.d and follow include/substack references (e.g. common-password, system-auth, password-auth). Consider control flags, ordering, pam_pwquality, pam_pwhistory, pam_faillock and pam_unix arguments, custom config paths and authselect-managed files where applicable. Do not edit or test authentication. Avoid copying secrets or unrelated module arguments. A configured module is not proof of effective policy.

**References:** [Documentation](https://man7.org/linux/man-pages/man5/pam.conf.5.html)
