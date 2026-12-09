# Encryption & Cryptographic Controls

Local configuration and observation only. See the [Windows README](../README.md) for shared prerequisites and evidence handling. Run from native-architecture Windows PowerShell 5.1 with authorized elevation where required; runtime validation is pending. No key material, recovery passwords, PINs, TPM owner authorization values or private keys are requested or exported. No configuration changes, network probes or certificate trust validation are performed. Protect evidence outside the repository.

Run the default checks with `./Windows/scripts/encryption.ps1` from the repository root. Explicit `-CheckId` selection enables opt-in checks. Complex BitLocker and Schannel checks use a single-check script invocation to avoid duplicating provider error handling. Manual-only checks are not part of automated collection.

## WIN-ENC-001 — BitLocker Volume & Protection Status

Retrieve current BitLocker protection and conversion state for volumes visible to the local provider.

```powershell
.\Windows\scripts\encryption.ps1 -CheckId WIN-ENC-001
```

**Notes:** Authorized elevation may be required. ProtectionStatus 0 = off, 1 = on, 2 = unknown; conversion status is separate. A fully encrypted volume can have protection suspended. Provider coverage is not a complete disk inventory; locked or unsupported volumes may return errors. No recovery material is requested.

**References:** [GetProtectionStatus](https://learn.microsoft.com/en-us/windows/win32/secprov/getprotectionstatus-win32-encryptablevolume), [GetConversionStatus](https://learn.microsoft.com/en-us/windows/win32/secprov/getconversionstatus-win32-encryptablevolume)

## WIN-ENC-002 — BitLocker Encryption Methods

Retrieve the actual encryption algorithm identifier for each provider-visible volume.

```powershell
.\Windows\scripts\encryption.ps1 -CheckId WIN-ENC-002
```

**Notes:** The native numeric method is retained; examples include 6 (XTS-AES 128) and 7 (XTS-AES 256). Compare against the actual volume state in WIN-ENC-001 and intended policy in WIN-ENC-011. Authorized elevation may be required.

**References:** [GetEncryptionMethod](https://learn.microsoft.com/en-us/windows/win32/secprov/getencryptionmethod-win32-encryptablevolume)

## WIN-ENC-003 — BitLocker Key Protector Types

Retrieve only BitLocker protector types, such as TPM or TPM plus PIN.

```powershell
.\Windows\scripts\encryption.ps1 -CheckId WIN-ENC-003
```

**Notes:** Opt-in. Authorized elevation required on typical systems. Protector IDs are used internally, not returned; recovery passwords, PINs and external keys are never requested. Type presence does not establish protection or successful recovery escrow. Do not substitute unrestricted protector dumps.

**References:** [GetKeyProtectors](https://learn.microsoft.com/en-us/windows/win32/secprov/getkeyprotectors-win32-encryptablevolume), [GetKeyProtectorType](https://learn.microsoft.com/en-us/windows/win32/secprov/getkeyprotectortype-win32-encryptablevolume)

## WIN-ENC-004 — Trusted Platform Module (TPM)

Retrieve TPM specification, manufacturer and initial provider-reported state.

```powershell
Get-CimInstance -Namespace 'root/CIMV2/Security/MicrosoftTpm' -ClassName Win32_Tpm -ErrorAction Stop |
    Select-Object SpecVersion, ManufacturerId, ManufacturerVersion,
        IsEnabled_InitialValue, IsActivated_InitialValue, IsOwned_InitialValue
```

**Notes:** InitialValue properties are snapshots, not a live attestation or readiness test. No TPM owner authorization value, keys or endorsement certificates are requested. Provider availability varies; authorized elevation may be required.

**References:** [Win32_Tpm](https://learn.microsoft.com/en-us/windows/win32/secprov/win32-tpm)

## WIN-ENC-005 — Secure Boot Status

Query the actual Secure Boot state on UEFI systems.

```powershell
Confirm-SecureBootUEFI -ErrorAction Stop
```

**Notes:** Requires authorized elevation. Unsupported firmware can cause an error rather than false; do not treat an error as disabled. No firmware changes are performed.

**References:** [Confirm-SecureBootUEFI](https://learn.microsoft.com/en-us/powershell/module/secureboot/confirm-securebootuefi)

## WIN-ENC-006 — Schannel TLS & SSL Protocol Configuration

Retrieve explicit Schannel registry overrides for SSL/TLS protocol versions on both client and server sides.

```powershell
.\Windows\scripts\encryption.ps1 -CheckId WIN-ENC-006
```

**Notes:** Missing keys or values mean no explicit override at that location, not enabled or disabled. OS build defaults, supported versions and application-specific restrictions matter. This does not cover independent TLS libraries or verify negotiated protocols.

**References:** [TLS registry settings](https://learn.microsoft.com/en-us/windows-server/security/tls/tls-registry-settings)

## WIN-ENC-007 — TLS Cipher Suites

Retrieve the locally reported ordered TLS cipher suite list.

```powershell
Get-TlsCipherSuite -ErrorAction Stop | Select-Object Name, Protocols, Cipher, CipherLength, Exchange
```

**Notes:** The script preserves the provider order. Availability varies by Windows version; the list does not prove that an individual application or listener negotiates every suite. No network connections are made.

**References:** [Get-TlsCipherSuite](https://learn.microsoft.com/en-us/powershell/module/tls/get-tlsciphersuite)

## WIN-ENC-008 — FIPS Algorithm Policy

Retrieve the local Windows FIPS algorithm policy registry setting.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\FIPSAlgorithmPolicy' -Name Enabled -ErrorAction Stop | Select-Object Enabled
```

**Notes:** Missing configuration is recorded separately in the script. This policy is not proof of FIPS validation or compliance for all applications and does not determine the security of every cryptographic operation.

**References:** [Windows FIPS 140 validation](https://learn.microsoft.com/en-us/windows/security/security-foundations/certification/fips-140-validation)

## WIN-ENC-009 — Local Machine Certificate Metadata

Retrieve selected certificate metadata from the local machine personal store.

```powershell
Get-ChildItem -LiteralPath 'Cert:\LocalMachine\My' -ErrorAction Stop |
    Select-Object Subject, Issuer, Thumbprint, NotBefore, NotAfter, HasPrivateKey,
        @{Name='SignatureAlgorithmOid';Expression={$_.SignatureAlgorithm.Value}}
```

**Notes:** Opt-in: certificate subjects and issuers may reveal internal names. HasPrivateKey is a Boolean association only; private keys and certificate contents are not exported. No chain building, revocation checking or network calls. Other stores and application-specific bindings are outside this check.

**References:** [Certificate provider](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.security/about/about_certificate_provider?view=powershell-5.1)

## WIN-ENC-010 — RDP Listener Certificate Configuration

Retrieve the configured RDP listener certificate thumbprint and binding type.

```powershell
Get-CimInstance -Namespace 'root/CIMV2/TerminalServices' -ClassName Win32_TSGeneralSetting -ErrorAction Stop |
    Select-Object TerminalName, SSLCertificateSHA1Hash, SSLCertificateSHA1HashType
```

**Notes:** Manual only. Authorized elevation may be required. Compare thumbprints with WIN-ENC-009 where applicable; self-signed RDP certificates may be in the Remote Desktop store. A SHA-1 thumbprint is an identifier, not the certificate signature algorithm. No connection or certificate validation is performed. See WIN-NET-002 for listener security settings.

**References:** [RDP listener certificate configuration](https://learn.microsoft.com/en-us/troubleshoot/windows-server/remote/remote-desktop-listener-certificate-configurations)

## WIN-ENC-011 — BitLocker Group Policy Configuration

Review locally recorded Group Policy encryption-method selections.

```powershell
Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Policies\Microsoft\FVE' -ErrorAction Stop |
    Select-Object EncryptionMethod, EncryptionMethodWithXtsOs,
        EncryptionMethodWithXtsFdv, EncryptionMethodWithXtsRdv
```

**Notes:** Manual only. These are policy settings, not actual volume encryption. Missing values may indicate defaults or management through another policy channel. Review MDM/CSP configuration separately where applicable. No recovery information is queried.

**References:** [Configure BitLocker](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/configure)

## WIN-ENC-012 — TLS Elliptic Curves

Retrieve the locally available TLS elliptic curve list.

```powershell
Get-TlsEccCurve -ErrorAction Stop | Select-Object Name
```

**Notes:** Manual only. Cmdlet availability depends on OS version. No negotiated curve or remote endpoint behavior is tested.

**References:** [TLS module](https://learn.microsoft.com/en-us/powershell/module/tls/), [Manage TLS](https://learn.microsoft.com/en-us/windows-server/security/tls/manage-tls)
