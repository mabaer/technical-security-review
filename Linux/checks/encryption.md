# Encryption

Draft. Target: common Linux distributions; Bash 4+ for optional collection. Local metadata only; no direct block-device probes in automated checks, no key retrieval, encryption/decryption, TPM commands, firmware changes or external connections. Device and certificate metadata can be sensitive. Run script invocations from the repository root.

## LIN-ENC-001 — Block Device Encryption Topology

Retrieve visible block device topology using names and device types only.

```bash
lsblk -o NAME,TYPE
```

**Notes:** No filesystem signatures, mount paths, UUIDs or raw device reads requested. TYPE=crypt indicates a visible crypt mapping; not proof of coverage, LUKS format, or encryption of every device. Storage may be outside the current namespace.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/lsblk.8.html)

## LIN-ENC-002 — LUKS Device Metadata Inventory

Identify block devices with cached udev filesystem type crypto_LUKS.

```bash
bash Linux/scripts/encryption.sh --check-id LIN-ENC-002
```

**Notes:** Opt-in. Requires lsblk supporting --properties-by; uses udev,none to prevent direct disk probing. Reports cached visible metadata only, which may be absent or stale. No UUIDs, labels, mount paths, key material or header reads. Older versions report not_supported; no fallback to blkid.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/lsblk.8.html)

## LIN-ENC-003 — Crypttab File Metadata

Retrieve the standard crypttab entry metadata, not its contents.

```bash
stat -c '%n | %F | mode=%a uid=%u gid=%g' -- /etc/crypttab
```

**Notes:** Final symlinks are not dereferenced. Key paths, keyfile contents, mapping options and secrets are excluded. Metadata alone does not establish active encryption.

**References:** [Documentation](https://www.freedesktop.org/software/systemd/man/latest/crypttab.html)

## LIN-ENC-004 — System-Wide Cryptographic Policy

Retrieve the selected system crypto-policy name where the native tool is available.

```bash
update-crypto-policies --show
```

**Notes:** Applicable to distributions providing crypto-policies (e.g. RHEL family). This is configured policy, not proof that every application has loaded or obeys it. No policy changes.

**References:** [Documentation](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/8/html/system_design_guide/using-the-system-wide-cryptographic-policies_system-design-guide)

## LIN-ENC-005 — Kernel FIPS Mode

Retrieve the visible kernel FIPS mode indicator.

```bash
cat /proc/sys/crypto/fips_enabled
```

**Notes:** Missing interface is unknown, not zero. A value of 1 is not proof of FIPS validation of every component or application; verify supported module versions and actual application configuration.

**References:** [Documentation](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/8/html/security_hardening/switching-rhel-to-fips-mode_security-hardening)

## LIN-ENC-006 — OpenSSL Version

Retrieve the local OpenSSL command-line version.

```bash
openssl version
```

**Notes:** Does not enumerate providers, application-linked library versions, vendor backports or enabled protocols. No cryptographic operations or connections intended.

**References:** [Documentation](https://docs.openssl.org/3.0/man1/openssl-version/)

## LIN-ENC-007 — TPM Device Availability

List visible TPM class entries without interacting with the hardware.

```bash
bash Linux/scripts/encryption.sh --check-id LIN-ENC-007
```

**Notes:** Only sysfs device names matching tpm followed by digits. No TPM commands, PCR reads, key inventory or attestation. A visible TPM may be virtual; absence from the current namespace is not proof of host absence.

**References:** [Documentation](https://docs.kernel.org/security/tpm/index.html)

## LIN-ENC-008 — Selected Encrypted Device Mapping Status

Review status and cipher metadata of a selected active mapping.

```bash
cryptsetup status example_mapping
```

**Notes:** Manual only. Replace example_mapping with an authorized existing local mapping. Requires appropriate privileges; output can include device paths. No open, close or suspend operations; never use dmsetup table --showkeys.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/cryptsetup-status.8.html)

## LIN-ENC-009 — Selected LUKS Header Metadata

Inspect selected algorithm and format fields from a known LUKS device header.

```bash
(
    set -o pipefail
    cryptsetup luksDump /dev/example | awk '
        /^[[:space:]]*(Version|Cipher name|Cipher mode|Hash spec|MK bits|cipher|sector|PBKDF|Hash|AF stripes):[[:space:]]*/ {print}
        /^[[:space:]]*Key:[[:space:]]*[0-9]+[[:space:]]+bits[[:space:]]*$/ {print}
    '
)
```

**Notes:** Manual only. Replace /dev/example with an explicitly authorized local LUKS device; confirm storage I/O is acceptable. The filtered header inventory is not a complete keyslot or token review. Never add --dump-volume-key, --dump-master-key or header export options. Do not collect salts, digests, token blobs or raw headers.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/cryptsetup-luksDump.8.html)

## LIN-ENC-010 — Secure Boot Status

Retrieve Secure Boot status using the local UEFI utility.

```bash
mokutil --sb-state
```

**Notes:** Manual only. Requires mokutil and accessible UEFI variables. A non-UEFI system or restricted guest may not expose them. No key enrollment, variable changes or firmware changes. Secure Boot does not establish disk encryption.

**References:** [Documentation](https://manpages.debian.org/trixie/mokutil/mokutil.1.en.html)

## LIN-ENC-011 — Selected Public Certificate Metadata

Retrieve public certificate identity, validity and SHA-256 fingerprint.

```bash
openssl x509 -in /path/to/public-cert.pem -noout -subject -issuer -dates -fingerprint -sha256
```

**Notes:** Manual only. Choose a known local public certificate file, not a private key, PKCS#12 container, remote URI or mixed secret bundle. Subject and issuer may be sensitive. This does not verify trust, hostname, revocation or live deployment.

**References:** [Documentation](https://docs.openssl.org/3.0/man1/openssl-x509/)
