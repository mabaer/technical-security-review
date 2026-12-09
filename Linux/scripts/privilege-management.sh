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

policy_sources() {
    readable_file /etc/nsswitch.conf || return $?
    need awk || return $?
    awk '/^[[:space:]]*sudoers[[:space:]]*:/ {sub(/#.*/, ""); print NR ": " $0; n++} END {if(!n) print "No explicit sudoers source entry found"}' /etc/nsswitch.conf
}
# Inspect standard local paths only; do not resolve policy includes.
sudo_files() {
    local mode=$1 f dir=/etc/sudoers.d main=/etc/sudoers ok=0 errors=0 rc=0
    local -a paths=(/etc/sudoers)
    if [[ -L $dir ]]; then
        printf 'Skipping symbolic-link drop-in directory: %s\n' "$dir" >&2; errors=1
    elif [[ -d $dir ]]; then
        if [[ ! -r $dir || ! -x $dir ]]; then
            printf 'Cannot enumerate %s\n' "$dir" >&2; errors=1
        else
            for f in "$dir"/*; do
                [[ -e $f || -L $f ]] || continue
                # sudo @includedir ignores names containing dots or ending in ~.
                [[ ${f##*/} != *.* && ${f##*/} != *~ ]] || continue
                paths+=("$f")
            done
        fi
    elif [[ -e $dir ]]; then
        printf 'Not a directory: %s\n' "$dir" >&2; errors=1
    fi
    if [[ $mode == metadata ]]; then
        need stat || return $?
        if [[ -e $dir || -L $dir ]]; then
            if stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$dir"; then ((ok+=1)); else errors=1; fi
        fi
    else
        need awk || return $?
    fi
    for f in "${paths[@]}"; do
        if [[ ! -e $f && ! -L $f ]]; then
            printf 'Missing or not visible: %s\n' "$f" >&2; errors=1; rc=11; continue
        fi
        if [[ $mode == metadata ]]; then
            if stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f"; then ((ok+=1)); else errors=1; fi
            continue
        fi
        if [[ -L $f || ! -f $f ]]; then
            printf 'Skipping symbolic link or non-regular file: %s\n' "$f" >&2; errors=1; continue
        fi
        if readable_file "$f"; then :; else rc=$?; errors=1; continue; fi
        printf 'Source: %s\n' "$f"
        # Lexical hints only; output fixed indicator labels, never full policy lines.
        if awk '{
            s=$0; sub(/^[[:space:]]+/, "", s);
            if(s~/^[@#]include(dir)?([[:space:]]|$)/) {print NR ": INCLUDE_DIRECTIVE"; n++; next}
            if(s~/^#|^$/) next;
            if(s~/^Defaults([[:space:]:@!>]|$)/) {print NR ": DEFAULTS"; n++}
            if(s~/(^|[^[:alnum:]_])NOPASSWD[[:space:]]*:/) {print NR ": NOPASSWD"; n++}
            if(s~/(^|[^[:alnum:]_])SETENV[[:space:]]*:/) {print NR ": SETENV"; n++}
        } END {if(!n) print "No selected lexical indicators found"}' "$f"; then ((ok+=1)); else errors=1; fi
    done
    if ((errors)); then
        if ((ok)); then return 10; fi
        if ((rc==12)); then return 12; fi
        if ((rc==11)) && [[ ! -e $main && ! -L $main && ! -e $dir && ! -L $dir ]]; then return 11; fi
        return 10
    fi
    return 0
}
sudo_metadata() { sudo_files metadata; }
sudo_indicators() { sudo_files indicators; }
privileged_groups() {
    readable_file /etc/group || return $?
    readable_file /etc/passwd || return $?
    need awk || return $?
    printf 'Group\tGID\tMembershipSource\tMembers\n'
    awk -F: 'FILENAME==ARGV[1] {if(NF==4 && $3~/^[0-9]+$/ && ($3+0==0 || $1~/^(sudo|wheel|admin|docker|lxd|disk|libvirt)$/)) {g[$3+0]=(g[$3+0]==""?$1:g[$3+0] "," $1); printf "%s\t%s\tlisted\t%s\n",$1,$3,$4} next} NF==7 && $4~/^[0-9]+$/ && (($4+0) in g) {printf "%s\t%s\tprimary\t%s\n",g[$4+0],$4,$1}' /etc/group /etc/passwd
}

ids=(LIN-PRV-001 LIN-PRV-002 LIN-PRV-003 LIN-PRV-004)
declare -A titles functions modes
titles[LIN-PRV-001]='Sudoers Policy Source Configuration'
functions[LIN-PRV-001]=policy_sources
modes[LIN-PRV-001]='Default'
titles[LIN-PRV-002]='Sudoers File & Drop-in Metadata'
functions[LIN-PRV-002]=sudo_metadata
modes[LIN-PRV-002]='Default'
titles[LIN-PRV-003]='Security-Relevant Local Group Memberships'
functions[LIN-PRV-003]=privileged_groups
modes[LIN-PRV-003]='Default'
titles[LIN-PRV-004]='Sudoers Policy Indicators'
functions[LIN-PRV-004]=sudo_indicators
modes[LIN-PRV-004]='Opt-in'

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
