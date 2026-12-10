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

os_release() {
    local f=/etc/os-release
    [[ -e $f || -L $f ]] || f=/usr/lib/os-release
    readable_file "$f" || return $?
    need awk || return $?
    printf 'Source: %s\n' "$f"
    awk '/^(ID|ID_LIKE|NAME|PRETTY_NAME|VERSION|VERSION_ID|VERSION_CODENAME|BUILD_ID|VARIANT_ID)=/ {print; n++} END {if (!n) exit 10}' "$f"
}
kernel() { uname -srm; }
node_name() { uname -n; }
boot_uptime() {
    readable_file /proc/uptime || return $?
    readable_file /proc/stat || return $?
    need awk || return $?
    awk 'NR==1 {print "UptimeSeconds: " $1; n++} END {if (!n) exit 10}' /proc/uptime || return $?
    awk '$1=="btime" {print "BootTimeEpoch: " $2; n++} END {if (!n) exit 10}' /proc/stat
}
resources() {
    readable_file /proc/meminfo || return $?
    need awk || return $?
    local rc=0
    if command -v getconf >/dev/null 2>&1; then
        printf 'OnlineLogicalProcessors: '
        getconf _NPROCESSORS_ONLN || rc=10
    else printf 'getconf unavailable\n' >&2; rc=10; fi
    awk '/^(MemTotal|MemAvailable|SwapTotal):/ {print; n++} END {if (!n) exit 10}' /proc/meminfo || return $?
    return "$rc"
}
init_context() {
    readable_file /proc/1/comm || return $?
    printf 'PID1Command: '
    cat /proc/1/comm
}

ids=(LIN-SYS-001 LIN-SYS-002 LIN-SYS-003 LIN-SYS-004 LIN-SYS-005 LIN-SYS-006)
declare -A titles functions
titles[LIN-SYS-001]='Operating System Distribution & Version'
functions[LIN-SYS-001]=os_release
titles[LIN-SYS-002]='Running Kernel & Architecture'
functions[LIN-SYS-002]=kernel
titles[LIN-SYS-003]='Local Hostname'
functions[LIN-SYS-003]=node_name
titles[LIN-SYS-004]='Boot Time & Uptime'
functions[LIN-SYS-004]=boot_uptime
titles[LIN-SYS-005]='CPU & Memory Information'
functions[LIN-SYS-005]=resources
titles[LIN-SYS-006]='Init Process Context'
functions[LIN-SYS-006]=init_context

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
