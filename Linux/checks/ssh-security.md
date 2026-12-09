# SSH Security

Draft. Target: OpenSSH server on common Linux distributions; Bash 4+ for the optional script. Automated checks inspect /etc/ssh/sshd_config and conventional /etc/ssh/sshd_config.d/*.conf candidates only. Run script invocations from the repository root. The static inventory is not an OpenSSH parser and does not resolve includes, Match conditions, defaults, command-line overrides or distribution crypto policy. Candidate files may not be included. No SSH connections, daemon execution or private key content collection in automated checks.

## LIN-SSH-001 — SSH Server Configuration File Metadata

Retrieve file type, numeric ownership and permissions of the standard configuration and visible drop-in candidates.

```bash
bash Linux/scripts/ssh-security.sh --check-id LIN-SSH-001
```

**Notes:** Does not dereference symlink entries or enumerate arbitrary Include paths. Missing files may indicate another configuration path or a missing server, not a disabled control.

**References:** [sshd_config(5)](https://man.openbsd.org/sshd_config)

## LIN-SSH-002 — SSH Authentication Configuration

Retrieve selected explicit authentication directives, including root login, password, public key, keyboard-interactive, PAM, empty passwords, authentication methods and maximum authentication attempts.

```bash
bash Linux/scripts/ssh-security.sh --check-id LIN-SSH-002
```

**Notes:** Source file and line numbers are retained. Only simple literal settings are emitted; complex or unparsed values are indicated without dumping the line. Include and Match arguments are omitted. Missing directives do not establish defaults. Disabling password authentication does not necessarily disable keyboard-interactive authentication. Use the installed Linux OpenSSH manual for distribution-specific options such as UsePAM.

**References:** [sshd_config(5)](https://man.openbsd.org/sshd_config), [Debian OpenSSH server manual](https://manpages.debian.org/trixie/openssh-server/sshd_config.5.en.html)

## LIN-SSH-003 — SSH Forwarding & Session Restrictions

Retrieve selected literal forwarding, tunneling, X11, environment, session and authentication timeout settings.

```bash
bash Linux/scripts/ssh-security.sh --check-id LIN-SSH-003
```

**Notes:** Same static scope as LIN-SSH-002. Complex values may be omitted and reported as partial evidence. Forwarding restrictions are not a complete isolation boundary for users with shell access. No session or network tests are performed.

**References:** [sshd_config(5)](https://man.openbsd.org/sshd_config)

## LIN-SSH-004 — SSH Cryptographic Configuration

Retrieve explicit cipher, MAC, key exchange, host key, public key and CA signature algorithm directives and RSA size configuration where present.

```bash
bash Linux/scripts/ssh-security.sh --check-id LIN-SSH-004
```

**Notes:** Algorithm modifiers (+, - and ^) are preserved; they modify version-specific defaults. Distribution crypto policy, external includes and daemon options may change the result. No algorithm negotiation or key reads. Inspect effective settings separately.

**References:** [sshd_config(5)](https://man.openbsd.org/sshd_config)

## LIN-SSH-005 — SSH Access & Trust Boundary Indicators

Identify source locations of selected directives for allowed/denied users or groups, key/principal sources, trusted CAs, revocation, forced commands, chroots and forwarding destinations.

```bash
bash Linux/scripts/ssh-security.sh --check-id LIN-SSH-005
```

**Notes:** Opt-in. Directive names and line numbers only; arguments are omitted. Review actual applicable values locally if authorized. Presence does not establish enforcement or absence of bypass routes; includes and Match expressions are not resolved.

**References:** [sshd_config(5)](https://man.openbsd.org/sshd_config)

## LIN-SSH-006 — SSH Host Key File Metadata

Retrieve file type, numeric ownership and mode of conventional host key and public key filenames.

```bash
bash Linux/scripts/ssh-security.sh --check-id LIN-SSH-006
```

**Notes:** Opt-in. Metadata only; does not open or export keys, follow symlinks or resolve custom HostKey paths. Candidate presence is not proof of daemon use. No fingerprinting of private key files.

**References:** [sshd(8)](https://man.openbsd.org/sshd)

## LIN-SSH-007 — Effective SSH Server Configuration

Evaluate the installed server's configuration using native extended test mode without starting the daemon.

```bash
/usr/sbin/sshd -T
```

**Notes:** Manual only. Requires an installed server and may require an already authorized privileged shell, readable host keys and runtime prerequisites. Verify actual service configuration path and startup options first; specify -f only for a verified authorized local file. The command can process includes and check key sanity internally. It does not print private key contents, but raw configuration output can disclose internal paths, commands or sensitive arguments. Redact before storing. This describes evaluated on-disk configuration, not necessarily the configuration loaded by a running daemon. Match rules need context-specific evaluation.

**References:** [sshd(8)](https://man.openbsd.org/sshd)

## LIN-SSH-008 — Context-Specific Effective SSH Configuration

Evaluate applicable Match rules for one explicitly selected connection context.

```bash
/usr/sbin/sshd -T -C 'user=exampleuser,host=client.example.com,addr=192.0.2.10,laddr=192.0.2.20,lport=22'
```

**Notes:** Manual only. Replace example values with an authorized real or synthetic context as appropriate. Confirm user/group and resolver scope before execution; Match evaluation can involve local identity resolution and external NSS sources. No SSH login is attempted. Same key access and output handling precautions as LIN-SSH-007. A single context is not comprehensive coverage; verify relevant Match conditions individually.

**References:** [sshd(8)](https://man.openbsd.org/sshd), [sshd_config(5)](https://man.openbsd.org/sshd_config)

## LIN-SSH-009 — SSH Server Configuration Validation

Check server configuration validity and host key sanity using native test mode.

```bash
/usr/sbin/sshd -t
```

**Notes:** Manual only. Requires installed OpenSSH server and sufficient permissions; may read configured host keys and includes. Confirm scope and paths first. Do not generate keys, create runtime directories, reload or restart the daemon as part of this check. Success does not establish secure settings or loaded runtime configuration.

**References:** [sshd(8)](https://man.openbsd.org/sshd)

## LIN-SSH-010 — Selected Authorized Keys File Permissions

Inspect ownership and modes of a selected local user's home, SSH directory and authorized key file without reading key contents.

```bash
stat -c '%n | %F | mode=%a uid=%u gid=%g' -- \
    /home/exampleuser /home/exampleuser/.ssh /home/exampleuser/.ssh/authorized_keys
```

**Notes:** Manual only. Replace with explicit authorized local paths, validate all path components for symlinks and remote mounts before running. AuthorizedKeysFile may specify other locations or none; keys may come from an external command. Consider ACLs, ownership and StrictModes separately. No key contents are returned.

**References:** [sshd_config(5)](https://man.openbsd.org/sshd_config), [sshd(8)](https://man.openbsd.org/sshd)

## LIN-SSH-011 — SSH Public Host Key Fingerprints

Retrieve fingerprint and key size of an explicitly selected public host key.

```bash
ssh-keygen -l -f /etc/ssh/ssh_host_ed25519_key.pub
```

**Notes:** Manual only. Verify target is an authorized local regular public-key file, not a private key or symlink, before running. The output can include a comment. A fingerprint identifies the selected file; it does not prove which key a running daemon presents. Never remove the .pub suffix to inspect private keys.

**References:** [ssh-keygen(1)](https://man.openbsd.org/ssh-keygen)
