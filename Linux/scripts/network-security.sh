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

interfaces() { need ip || return $?; ip -o link show; }
addresses() { need ip || return $?; ip -o address show; }
routes() {
    need ip || return $?
    local ok=0 bad=0
    printf 'IPv4:\n'; if ip -4 route show table all; then ((ok+=1)); else bad=1; fi
    printf 'IPv6:\n'; if ip -6 route show table all; then ((ok+=1)); else bad=1; fi
    if ((bad)); then if ((ok)); then return 10; else return 1; fi; fi
    return 0
}
tcp_listen() { need ss || return $?; ss -lnt; }
udp_sockets() { need ss || return $?; ss -lnu; }
tcp_established() { need ss || return $?; ss -nt state established; }
network_sysctls() {
    local key path value ok=0 missing=0 denied=0 bad=0
    local -a keys=(ipv4/ip_forward ipv4/tcp_syncookies
        ipv4/conf/all/accept_redirects ipv4/conf/default/accept_redirects
        ipv4/conf/all/secure_redirects ipv4/conf/default/secure_redirects
        ipv4/conf/all/send_redirects ipv4/conf/default/send_redirects
        ipv4/conf/all/accept_source_route ipv4/conf/default/accept_source_route
        ipv4/conf/all/rp_filter ipv4/conf/default/rp_filter
        ipv4/conf/all/log_martians ipv4/conf/default/log_martians
        ipv6/conf/all/forwarding ipv6/conf/default/forwarding
        ipv6/conf/all/accept_redirects ipv6/conf/default/accept_redirects
        ipv6/conf/all/accept_source_route ipv6/conf/default/accept_source_route
        ipv6/conf/all/accept_ra ipv6/conf/default/accept_ra
        ipv6/conf/all/disable_ipv6 ipv6/conf/default/disable_ipv6)
    for key in "${keys[@]}"; do
        path=/proc/sys/net/$key
        if [[ ! -e $path ]]; then printf '%s: unavailable\n' "$key"; ((missing+=1)); continue; fi
        if [[ ! -r $path ]]; then printf '%s: unreadable\n' "$key" >&2; ((denied+=1)); continue; fi
        if IFS= read -r value < "$path"; then printf '%s = %s\n' "$key" "$value"; ((ok+=1)); else ((bad+=1)); fi
    done
    if ((ok)); then if ((missing+denied+bad)); then return 10; else return 0; fi; fi
    if ((bad)); then return 1; elif ((denied)); then return 12; else return 11; fi
}

ids=(LIN-NET-001 LIN-NET-002 LIN-NET-003 LIN-NET-004 LIN-NET-005 LIN-NET-006 LIN-NET-007)
declare -A titles functions modes
titles[LIN-NET-001]='Network Interface Inventory'
functions[LIN-NET-001]=interfaces
modes[LIN-NET-001]='Default'
titles[LIN-NET-002]='Local IP Address Configuration'
functions[LIN-NET-002]=addresses
modes[LIN-NET-002]='Default'
titles[LIN-NET-003]='Routing Table Inventory'
functions[LIN-NET-003]=routes
modes[LIN-NET-003]='Opt-in'
titles[LIN-NET-004]='TCP Listening Sockets'
functions[LIN-NET-004]=tcp_listen
modes[LIN-NET-004]='Default'
titles[LIN-NET-005]='UDP Listening/Unconnected Sockets'
functions[LIN-NET-005]=udp_sockets
modes[LIN-NET-005]='Default'
titles[LIN-NET-006]='Established TCP Connections'
functions[LIN-NET-006]=tcp_established
modes[LIN-NET-006]='Opt-in'
titles[LIN-NET-007]='Network Kernel Security Settings'
functions[LIN-NET-007]=network_sysctls
modes[LIN-NET-007]='Default'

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
