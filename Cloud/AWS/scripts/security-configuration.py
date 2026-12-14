# SPDX-License-Identifier: MIT
from _common import Check, CollectionError, run_module

CHECKS = {
    'AWS-CFG-001': Check('Root Credential and MFA Metadata', 'Default', 'Account',
        lambda s: s.read("iam", "get-account-summary", 'SummaryMap.{AccountMFAEnabled:AccountMFAEnabled,AccountAccessKeysPresent:AccountAccessKeysPresent,AccountPasswordPresent:AccountPasswordPresent,AccountSigningCertificatesPresent:AccountSigningCertificatesPresent}', required=("AccountMFAEnabled", "AccountAccessKeysPresent", "AccountPasswordPresent", "AccountSigningCertificatesPresent"))),
    'AWS-CFG-002': Check('IAM Account Password Policy', 'Default', 'Account',
        lambda s: s.read("iam", "get-account-password-policy", 'PasswordPolicy.{MinimumPasswordLength:MinimumPasswordLength,RequireSymbols:RequireSymbols,RequireNumbers:RequireNumbers,RequireUppercaseCharacters:RequireUppercaseCharacters,RequireLowercaseCharacters:RequireLowercaseCharacters,AllowUsersToChangePassword:AllowUsersToChangePassword,ExpirePasswords:ExpirePasswords,MaxPasswordAge:MaxPasswordAge,PasswordReusePrevention:PasswordReusePrevention,HardExpiry:HardExpiry}', required=("MinimumPasswordLength", "RequireSymbols", "RequireNumbers", "RequireUppercaseCharacters", "RequireLowercaseCharacters", "AllowUsersToChangePassword", "ExpirePasswords"))),
}

if __name__ == "__main__":
    raise SystemExit(run_module(CHECKS))
