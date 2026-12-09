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
boot_flags() {
    need awk || return $?
    readable_file /proc/cmdline || return $?
    awk '{for(i=1;i<=NF;i++) if($i ~ /^(quiet|nosmt|nospectre_v1|nospectre_v2|nopti|nokaslr|selinux=[01]|enforcing=[01]|apparmor=[01]|audit=[01]|mitigations=(off|auto|auto,nosmt)|lockdown=(none|integrity|confidentiality)|pti=(on|off|auto))$/) {print $i; n++}} END {if(!n) print "No recognized tokens observed"}' /proc/cmdline
}
core_config() {
    local p bad=0
    if readable_file /proc/sys/kernel/core_pattern && IFS= read -r p </proc/sys/kernel/core_pattern; then
        case $p in \|*) printf 'core_pattern: pipe handler\n';; /*) printf 'core_pattern: absolute file pattern\n';; '') printf 'core_pattern: empty\n';; *) printf 'core_pattern: relative file pattern\n';; esac
    else bad=1; fi
    printf 'Shell soft core size: '; ulimit -Sc || bad=1
    printf 'Shell hard core size: '; ulimit -Hc || bad=1
    if ((bad)); then return 10; fi
    return 0
}
sysctl_metadata() {
    need stat || return $?
    local f count=0 bad=0
    for f in /etc/sysctl.conf /etc/sysctl.d /run/sysctl.d /usr/local/lib/sysctl.d /usr/lib/sysctl.d /lib/sysctl.d; do
        if [[ -e $f || -L $f ]]; then ((count+=1)); stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f" || bad=1; fi
    done
    if ((bad)); then return 10; fi
    if ((!count)); then return 11; fi
    return 0
}
resource_limits() {
    local flag bad=0
    for flag in Sc Hc Sn Hn Su Hu; do printf 'ulimit -%s: ' "$flag"; ulimit -"$flag" || bad=1; done
    if ((bad)); then return 10; fi
    return 0
}
kernel_flags() {
    local key path count=0 bad=0 value
    for key in kernel/sysrq kernel/core_uses_pid kernel/core_pipe_limit fs/protected_fifos fs/protected_regular; do
        path=/proc/sys/$key
        if [[ ! -e $path ]]; then printf '%s: not visible\n' "$key"; continue; fi
        if [[ ! -r $path ]] || ! IFS= read -r value <"$path"; then bad=1; continue; fi
        if [[ $value =~ ^[0-9]+$ ]]; then printf '%s: %s\n' "$key" "$value"; ((count+=1)); else bad=1; fi
    done
    if ((bad)); then return 10; fi
    if ((!count)); then return 11; fi
    return 0
}

ids=(LIN-CFG-001 LIN-CFG-002 LIN-CFG-003 LIN-CFG-004 LIN-CFG-005)
declare -A titles functions modes
titles[LIN-CFG-001]='Selected Kernel Boot Security Parameters'
functions[LIN-CFG-001]=boot_flags
modes[LIN-CFG-001]='Default'
titles[LIN-CFG-002]='Core Dump Routing and Limits'
functions[LIN-CFG-002]=core_config
modes[LIN-CFG-002]='Default'
titles[LIN-CFG-003]='Persistent Sysctl Configuration Metadata'
functions[LIN-CFG-003]=sysctl_metadata
modes[LIN-CFG-003]='Default'
titles[LIN-CFG-004]='Current Shell Resource Limits'
functions[LIN-CFG-004]=resource_limits
modes[LIN-CFG-004]='Default'
titles[LIN-CFG-005]='Security-Relevant Kernel Settings'
functions[LIN-CFG-005]=kernel_flags
modes[LIN-CFG-005]='Default'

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
