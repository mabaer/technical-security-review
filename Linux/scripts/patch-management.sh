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
manager_inventory() {
    local tool location count=0
    for tool in dpkg-query apt-cache rpm dnf yum zypper; do
        if location=$(command -v "$tool"); then printf '%s: available\n' "$tool"; ((count+=1)); fi
    done
    if ((!count)); then printf 'No listed tools visible on PATH\n'; fi
    return 0
}
dpkg_rows() {
    need dpkg-query || return $?
    need awk || return $?
    readable_file /var/lib/dpkg/status || return $?
    local out
    out=$(dpkg-query --admindir=/var/lib/dpkg -W -f='${db:Status-Status}\t${binary:Package}\t${Version}\t${Architecture}\n') || return 1
    printf '%s\n' "$out" | awk -F '\t' -v kernel="$1" '$1=="installed" && (!kernel || $2 ~ /^(linux-image-|linux-image:|linux-image$)/) {print $2 "\t" $3 "\t" $4; n++} END {if(!n) print "No matching installed records observed"}'
}
dpkg_inventory() { dpkg_rows 0; }
kernel_packages() { dpkg_rows 1; }
repo_metadata() {
    need stat || return $?
    local f count=0 bad=0
    for f in /etc/apt/sources.list /etc/apt/sources.list.d /etc/apt/apt.conf.d /etc/yum.conf /etc/dnf/dnf.conf /etc/yum.repos.d /etc/zypp/repos.d /etc/zypp/zypp.conf; do
        if [[ -e $f || -L $f ]]; then
            ((count+=1)); stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f" || bad=1
        fi
    done
    if ((bad)); then return 10; fi
    if ((!count)); then return 11; fi
    return 0
}
apt_periodic() {
    need awk || return $?
    local f count=0 bad=0
    for f in /etc/apt/apt.conf.d/[0-9][0-9]* /etc/apt/apt.conf; do
        [[ -e $f || -L $f ]] || continue
        ((count+=1))
        if [[ -L $f || ! -f $f || ! -r $f ]]; then printf 'Skipped unreadable or non-regular candidate: %s\n' "$f" >&2; bad=1; continue; fi
        awk '
            /^[[:space:]]*APT::Periodic::(Enable|Update-Package-Lists|Unattended-Upgrade|AutocleanInterval|Download-Upgradeable-Packages)[[:space:]]+"[0-9]+"[[:space:]]*;[[:space:]]*$/ {
                print FILENAME ":" FNR ": " $1, $2
            }
        ' "$f" || bad=1
    done
    if ((bad)); then return 10; fi
    if ((!count)); then return 11; fi
    printf 'Only exact numeric single-line candidates shown; effective policy not evaluated.\n'
}
reboot_marker() {
    if [[ -e /run/reboot-required || -L /run/reboot-required ]]; then printf 'Marker entry visible: /run/reboot-required\n'; return 0; fi
    printf 'Marker not visible; reboot requirement unknown\n'; return 11
}

ids=(LIN-PAT-001 LIN-PAT-002 LIN-PAT-004 LIN-PAT-005 LIN-PAT-006 LIN-PAT-007)
declare -A titles functions modes
titles[LIN-PAT-001]='Local Package Manager Availability'
functions[LIN-PAT-001]=manager_inventory
modes[LIN-PAT-001]='Default'
titles[LIN-PAT-002]='Installed Package Inventory (dpkg)'
functions[LIN-PAT-002]=dpkg_inventory
modes[LIN-PAT-002]='Opt-in'
titles[LIN-PAT-004]='Installed Kernel Packages (dpkg)'
functions[LIN-PAT-004]=kernel_packages
modes[LIN-PAT-004]='Default'
titles[LIN-PAT-005]='Package Repository Configuration Metadata'
functions[LIN-PAT-005]=repo_metadata
modes[LIN-PAT-005]='Default'
titles[LIN-PAT-006]='APT Automatic Update Configuration Indicators'
functions[LIN-PAT-006]=apt_periodic
modes[LIN-PAT-006]='Default'
titles[LIN-PAT-007]='Reboot Required Marker'
functions[LIN-PAT-007]=reboot_marker
modes[LIN-PAT-007]='Default'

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
