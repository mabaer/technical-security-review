#!/bin/bash
# SPDX-License-Identifier: MIT
# Technical Security Review | Linux | Draft
# Bash 4+; local read-only collection. Review before running.
set -u
export LC_ALL=C

usage() {
    printf 'Usage: bash %s [--check-id ID]... | --list-checks | --help\n' "${0##*/}"
}

# Return codes used by check functions: 10 partial, 11 not_supported,
# 12 access_denied, 13 not_applicable. Other nonzero codes are errors.
need() {
    command -v "$1" >/dev/null 2>&1 || { printf 'Missing command: %s\n' "$1" >&2; return 11; }
}
readable_file() {
    local f=$1
    if [[ ! -e $f ]]; then printf 'File missing or not visible: %s\n' "$f" >&2; return 11; fi
    if [[ ! -f $f ]]; then printf 'Not a regular file: %s\n' "$f" >&2; return 11; fi
    if [[ ! -r $f ]]; then printf 'File not readable: %s\n' "$f" >&2; return 12; fi
}

# Fixed kernel interfaces; no mounting or probing of missing interfaces.
read_kernel() {
    readable_file "$1" || return $?
    cat -- "$1"
}
block_topology() { need lsblk || return $?; lsblk -o NAME,TYPE; }
luks_inventory() {
    need lsblk || return $?
    need awk || return $?
    local help evidence
    help=$(lsblk --help) || return 1
    if [[ $help != *--properties-by* ]]; then printf 'lsblk lacks --properties-by; direct probing is not permitted\n' >&2; return 11; fi
    if [[ ! -d /run/udev/data || ! -r /run/udev/data || ! -x /run/udev/data ]]; then printf 'Readable udev database not visible\n' >&2; return 11; fi
    evidence=$(lsblk --properties-by udev,none --list --noheadings --raw -o KNAME,TYPE,FSTYPE) || return 1
    printf 'KNAME TYPE FSTYPE (cached udev matches only):\n'
    printf '%s\n' "$evidence" | awk '$3=="crypto_LUKS" {print $1, $2, $3; n++} END {if (!n) print "No cached crypto_LUKS entries observed"}'
}
crypttab_metadata() {
    need stat || return $?
    local f=/etc/crypttab
    if [[ ! -e $f && ! -L $f ]]; then printf 'Standard crypttab path not visible\n' >&2; return 11; fi
    stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f"
}
crypto_policy() { need update-crypto-policies || return $?; update-crypto-policies --show; }
fips_mode() { read_kernel /proc/sys/crypto/fips_enabled; }
openssl_version() { need openssl || return $?; openssl version; }
tpm_inventory() {
    local f name found=0
    if [[ ! -d /sys/class/tpm ]]; then printf 'TPM class not visible\n' >&2; return 11; fi
    if [[ ! -r /sys/class/tpm || ! -x /sys/class/tpm ]]; then return 12; fi
    for f in /sys/class/tpm/tpm*; do
        [[ -e $f ]] || continue
        name=${f##*/}
        if [[ $name =~ ^tpm[0-9]+$ ]]; then printf '%s\n' "$name"; ((found+=1)); fi
    done
    if ((!found)); then printf 'No TPM entries observed in visible class\n'; fi
    return 0
}

ids=(LIN-ENC-001 LIN-ENC-002 LIN-ENC-003 LIN-ENC-004 LIN-ENC-005 LIN-ENC-006 LIN-ENC-007)
declare -A titles functions modes
titles[LIN-ENC-001]='Block Device Encryption Topology'
functions[LIN-ENC-001]=block_topology
modes[LIN-ENC-001]='Default'
titles[LIN-ENC-002]='LUKS Device Metadata Inventory'
functions[LIN-ENC-002]=luks_inventory
modes[LIN-ENC-002]='Opt-in'
titles[LIN-ENC-003]='Crypttab File Metadata'
functions[LIN-ENC-003]=crypttab_metadata
modes[LIN-ENC-003]='Default'
titles[LIN-ENC-004]='System-Wide Cryptographic Policy'
functions[LIN-ENC-004]=crypto_policy
modes[LIN-ENC-004]='Default'
titles[LIN-ENC-005]='Kernel FIPS Mode'
functions[LIN-ENC-005]=fips_mode
modes[LIN-ENC-005]='Default'
titles[LIN-ENC-006]='OpenSSL Version'
functions[LIN-ENC-006]=openssl_version
modes[LIN-ENC-006]='Default'
titles[LIN-ENC-007]='TPM Device Availability'
functions[LIN-ENC-007]=tpm_inventory
modes[LIN-ENC-007]='Default'

selected=()
selected_count=0
while (( $# )); do
    case $1 in
        --check-id)
            if (( $# < 2 )); then usage >&2; exit 2; fi
            id=$2
            if [[ ! $id =~ ^LIN-[A-Z]+-[0-9]{3}$ ]]; then printf 'Invalid check ID: %s\n' "$id" >&2; exit 2; fi
            found=0
            for known in "${ids[@]}"; do [[ $known == "$id" ]] && found=1; done
            if (( ! found )); then printf 'Unknown or manual-only check: %s\n' "$id" >&2; exit 2; fi
            duplicate=0
            for known in ${selected[@]+"${selected[@]}"}; do [[ $known == "$id" ]] && duplicate=1; done
            if (( ! duplicate )); then selected+=("$id"); ((selected_count+=1)); fi
            shift 2 ;;
        --list-checks)
            if (( $# != 1 || selected_count != 0 )); then usage >&2; exit 2; fi
            for id in "${ids[@]}"; do printf '%s\t%s\t%s\n' "$id" "${titles[$id]}" "${modes[$id]}"; done
            exit 0 ;;
        --help)
            if (( $# != 1 || selected_count != 0 )); then usage >&2; exit 2; fi
            usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
if (( selected_count == 0 )); then selected=()
    for id in "${ids[@]}"; do
        if [[ ${modes[$id]} == Default ]]; then selected+=("$id"); fi
    done
fi
if [[ $(uname -s) != Linux ]]; then printf 'Linux is required.\n' >&2; exit 2; fi
failed=0
for id in "${selected[@]}"; do
    printf '\n=== %s | %s ===\n' "$id" "${titles[$id]}"
    printf 'CollectedAtUtc: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    printf 'Evidence:\n'
    ( "${functions[$id]}" )
    rc=$?
    case $rc in
        0) status=collected ;;
        10) status=partial ;;
        11) status=not_supported ;;
        12) status=access_denied ;;
        13) status=not_applicable ;;
        *) status=error ;;
    esac
    printf 'CollectionStatus: %s\n=== END %s ===\n' "$status" "$id"
    if [[ $status != collected && $status != not_applicable ]]; then failed=1; fi
done
exit "$failed"
