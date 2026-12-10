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

# Print allow-listed configured fields with source and line number. No sourcing.
login_fields() {
    local fields=$1 f=/etc/login.defs
    readable_file "$f" || return $?
    need awk || return $?
    printf 'Source: %s\n' "$f"
    awk -v keys="$fields" '$1 ~ ("^(" keys ")$") {print NR ": " $1 " " $2; n++} END {if (!n) print "No explicit selected settings found"}' "$f"
}
policy_file() {
    local f=$1 keys=$2
    readable_file "$f" || return $?
    need awk || return $?
    printf 'Source: %s\n' "$f"
    awk -v keys="$keys" '{
        sub(/#.*/, ""); sub(/^[[:space:]]+/, ""); sub(/[[:space:]]+$/, "");
        split($0, a, /[[:space:]=]+/);
        if (a[1] ~ ("^(" keys ")$")) {print NR ": " $0; n++}
    } END {if (!n) print "No explicit selected settings found"}' "$f"
}
aging_defaults() { login_fields 'PASS_MAX_DAYS|PASS_MIN_DAYS|PASS_WARN_AGE'; }
pwquality() {
    local f dir=/etc/security/pwquality.conf.d main=/etc/security/pwquality.conf
    local keys='minlen|difok|dcredit|ucredit|lcredit|ocredit|minclass|maxrepeat|maxsequence|maxclassrepeat|gecoscheck|dictcheck|usercheck|usersubstr|enforcing|enforce_for_root|local_users_only|retry'
    local count=0 errors=0
    # libpwquality reads drop-ins in lexical order, then the main file.
    if [[ -d $dir && ( ! -r $dir || ! -x $dir ) ]]; then
        printf 'Cannot enumerate %s\n' "$dir" >&2; errors=1
    else
        for f in "$dir"/*.conf; do
            [[ -e $f || -L $f ]] || continue
            if policy_file "$f" "$keys"; then ((count+=1)); else errors=1; fi
        done
    fi
    if [[ -e $main || -L $main ]]; then
        if policy_file "$main" "$keys"; then ((count+=1)); else errors=1; fi
    fi
    if (( count == 0 )); then
        if (( errors )); then return 10; fi
        printf 'No visible pwquality configuration files at the inspected paths.\n' >&2; return 11
    fi
    if (( errors )); then return 10; fi
    return 0
}
faillock() {
    policy_file /etc/security/faillock.conf 'deny|fail_interval|unlock_time|even_deny_root|root_unlock_time|local_users_only|silent|audit|no_log_info|admin_group'
}
pwhistory() {
    policy_file /etc/security/pwhistory.conf 'remember|retry|enforce_for_root|debug'
}
hash_defaults() { login_fields 'ENCRYPT_METHOD|SHA_CRYPT_MIN_ROUNDS|SHA_CRYPT_MAX_ROUNDS|YESCRYPT_COST_FACTOR|MD5_CRYPT_ENAB'; }

ids=(LIN-PWD-001 LIN-PWD-002 LIN-PWD-003 LIN-PWD-004 LIN-PWD-005)
declare -A titles functions
titles[LIN-PWD-001]='Password Aging Defaults'
functions[LIN-PWD-001]=aging_defaults
titles[LIN-PWD-002]='Password Quality Configuration'
functions[LIN-PWD-002]=pwquality
titles[LIN-PWD-003]='Account Lockout Configuration'
functions[LIN-PWD-003]=faillock
titles[LIN-PWD-004]='Password History Configuration'
functions[LIN-PWD-004]=pwhistory
titles[LIN-PWD-005]='Password Hash Algorithm Defaults'
functions[LIN-PWD-005]=hash_defaults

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
            for id in "${ids[@]}"; do printf '%s\t%s\tDefault\n' "$id" "${titles[$id]}"; done
            exit 0 ;;
        --help)
            if (( $# != 1 || selected_count != 0 )); then usage >&2; exit 2; fi
            usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
if (( selected_count == 0 )); then selected=("${ids[@]}"); fi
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
