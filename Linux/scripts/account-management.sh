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

local_users() {
    readable_file /etc/passwd || return $?
    need awk || return $?
    printf 'Name\tUID\tGID\tHome\tShell\n'
    awk -F: 'NF==7 && $3~/^[0-9]+$/ && $4~/^[0-9]+$/ {printf "%s\t%s\t%s\t%s\t%s\n",$1,$3,$4,$6,$7}' /etc/passwd
}
local_groups() {
    readable_file /etc/group || return $?
    need awk || return $?
    printf 'Name\tGID\tListedMembers\n'
    awk -F: 'NF==4 && $3~/^[0-9]+$/ {printf "%s\t%s\t%s\n",$1,$3,$4}' /etc/group
}
uid_zero() {
    readable_file /etc/passwd || return $?
    need awk || return $?
    printf 'Name\tUID\tGID\tShell\n'
    awk -F: 'NF==7 && $3~/^[0-9]+$/ && $3+0==0 {printf "%s\t%s\t%s\t%s\n",$1,$3,$4,$7}' /etc/passwd
}
id_ranges() {
    readable_file /etc/login.defs || return $?
    need awk || return $?
    awk '$1~/^(UID_MIN|UID_MAX|SYS_UID_MIN|SYS_UID_MAX|GID_MIN|GID_MAX|SYS_GID_MIN|SYS_GID_MAX)$/ {print NR ": " $1 " " $2; n++} END {if(!n) print "No explicit selected settings found"}' /etc/login.defs
}
shells() {
    readable_file /etc/passwd || return $?
    need awk || return $?
    printf 'Configured account shell counts (empty means default shell):\n'
    awk -F: 'NF==7 && $3~/^[0-9]+$/ {n[$7]++} END {for(s in n) printf "%s\t%d\n",(s==""?"(empty)":s),n[s]}' /etc/passwd || return $?
    if ! readable_file /etc/shells; then return 10; fi
    printf 'Listed shells in /etc/shells:\n'
    awk '/^[[:space:]]*\// {sub(/#.*/, ""); print}' /etc/shells || return 10
}
duplicate_ids() {
    local f errors=0 ok=0 col
    need awk || return $?
    for f in /etc/passwd /etc/group; do
        if ! readable_file "$f"; then errors=1; continue; fi
        col=3
        printf 'Source: %s\n' "$f"
        if awk -F: -v col="$col" '$col~/^[0-9]+$/ {id=$col+0; n[id]++; names[id]=(n[id]==1?$1:names[id] "," $1)} END {for(i in n) if(n[i]>1) {printf "%s\t%s\n",i,names[i]; found++} if(!found) print "No duplicate numeric IDs in parsed entries"}' "$f"; then ((ok+=1)); else errors=1; fi
    done
    if ((errors)); then if ((ok)); then return 10; else return 1; fi; fi
    return 0
}

ids=(LIN-ACC-001 LIN-ACC-002 LIN-ACC-003 LIN-ACC-004 LIN-ACC-005 LIN-ACC-006)
declare -A titles functions modes
titles[LIN-ACC-001]='Local User Accounts'
functions[LIN-ACC-001]=local_users
modes[LIN-ACC-001]='Default'
titles[LIN-ACC-002]='Local Group Inventory'
functions[LIN-ACC-002]=local_groups
modes[LIN-ACC-002]='Default'
titles[LIN-ACC-003]='Accounts with UID 0'
functions[LIN-ACC-003]=uid_zero
modes[LIN-ACC-003]='Default'
titles[LIN-ACC-004]='Configured User & Group ID Ranges'
functions[LIN-ACC-004]=id_ranges
modes[LIN-ACC-004]='Default'
titles[LIN-ACC-005]='Configured Login Shells'
functions[LIN-ACC-005]=shells
modes[LIN-ACC-005]='Default'
titles[LIN-ACC-006]='Duplicate Local User & Group IDs'
functions[LIN-ACC-006]=duplicate_ids
modes[LIN-ACC-006]='Default'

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
