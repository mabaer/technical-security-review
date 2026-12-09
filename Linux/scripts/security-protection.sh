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
lsm() { read_kernel /sys/kernel/security/lsm; }
selinux_runtime() { need getenforce || return $?; getenforce; }
selinux_parse() {
    awk '
        /^[[:space:]]*#/ {next}
        /^[[:space:]]*(SELINUX|SELINUXTYPE)[[:space:]]*=/ {
            key=$0; sub(/=.*/,"",key); gsub(/[[:space:]]/,"",key)
            val=$0; sub(/^[^=]*=/,"",val); sub(/[[:space:]]*#.*/,"",val); gsub(/^[[:space:]]+|[[:space:]]+$/,"",val)
            if ((key=="SELINUX" && val ~ /^(enforcing|permissive|disabled)$/) ||
                (key=="SELINUXTYPE" && val ~ /^(targeted|minimum|mls|strict|default)$/)) print NR ": " key "=" val
            else {print NR ": " key "=[unrecognized value withheld]"; bad=1}
            seen=1
        }
        END {if (bad || !seen) exit 10}
    ' "$1"
}
selinux_config() {
    need awk || return $?
    local f=/etc/selinux/config
    readable_file "$f" || return $?
    if [[ -L $f ]]; then printf 'Symlink configuration skipped: %s\n' "$f" >&2; return 10; fi
    selinux_parse "$f"
}
apparmor() { read_kernel /sys/module/apparmor/parameters/enabled; }
lockdown() { read_kernel /sys/kernel/security/lockdown; }
hardening() {
    local key path value ok=0 bad=0 denied=0 missing=0
    local -a keys=(kernel/randomize_va_space kernel/kptr_restrict kernel/dmesg_restrict
        kernel/yama/ptrace_scope kernel/perf_event_paranoid kernel/modules_disabled
        kernel/kexec_load_disabled kernel/unprivileged_bpf_disabled kernel/unprivileged_userns_clone
        fs/protected_hardlinks fs/protected_symlinks fs/protected_fifos fs/protected_regular fs/suid_dumpable vm/mmap_min_addr)
    for key in "${keys[@]}"; do
        path=/proc/sys/$key
        if [[ ! -e $path ]]; then printf '%s: unavailable\n' "$key"; ((missing+=1)); continue; fi
        if [[ ! -r $path ]]; then printf '%s: unreadable\n' "$key" >&2; ((denied+=1)); continue; fi
        if IFS= read -r value < "$path"; then printf '%s = %s\n' "$key" "$value"; ((ok+=1)); else ((bad+=1)); fi
    done
    if ((ok)); then if ((bad+denied+missing)); then return 10; else return 0; fi; fi
    if ((bad)); then return 1; elif ((denied)); then return 12; else return 11; fi
}
process_restrictions() {
    need awk || return $?
    awk '/^(NoNewPrivs|Seccomp|Seccomp_filters):/ {print; n++} END {if (!n) exit 11; if (n<3) exit 10}' "/proc/$$/status"
}
endpoint_services() {
    need systemctl || return $?
    if [[ ! -d /run/systemd/system ]]; then printf 'No local systemd system manager detected\n' >&2; return 11; fi
    local unit ok=0 bad=0
    for unit in mdatp.service falcon-sensor.service sentinelone.service sophos-spl.service clamav-daemon.service; do
        printf 'Unit: %s\n' "$unit"
        if systemctl --system --no-pager show "$unit" --property=Id,LoadState,ActiveState,SubState,UnitFileState; then ((ok+=1)); else ((bad+=1)); fi
    done
    if ((bad)); then if ((ok)); then return 10; else return 1; fi; fi
    return 0
}

ids=(LIN-PRO-001 LIN-PRO-002 LIN-PRO-003 LIN-PRO-004 LIN-PRO-005 LIN-PRO-006 LIN-PRO-007 LIN-PRO-008)
declare -A titles functions modes
titles[LIN-PRO-001]='Active Linux Security Modules (LSM)'
functions[LIN-PRO-001]=lsm
modes[LIN-PRO-001]='Default'
titles[LIN-PRO-002]='SELinux Runtime Enforcement'
functions[LIN-PRO-002]=selinux_runtime
modes[LIN-PRO-002]='Default'
titles[LIN-PRO-003]='SELinux Persistent Configuration'
functions[LIN-PRO-003]=selinux_config
modes[LIN-PRO-003]='Default'
titles[LIN-PRO-004]='AppArmor Kernel Status'
functions[LIN-PRO-004]=apparmor
modes[LIN-PRO-004]='Default'
titles[LIN-PRO-005]='Kernel Lockdown Status'
functions[LIN-PRO-005]=lockdown
modes[LIN-PRO-005]='Default'
titles[LIN-PRO-006]='Kernel Security Hardening Settings'
functions[LIN-PRO-006]=hardening
modes[LIN-PRO-006]='Default'
titles[LIN-PRO-007]='Current Process Security Restrictions'
functions[LIN-PRO-007]=process_restrictions
modes[LIN-PRO-007]='Default'
titles[LIN-PRO-008]='Endpoint Protection Service Inventory'
functions[LIN-PRO-008]=endpoint_services
modes[LIN-PRO-008]='Opt-in'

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
