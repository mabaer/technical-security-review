#!/bin/bash
# SPDX-License-Identifier: MIT
# Technical Security Review | Linux | Draft
# Review the complete trusted local checkout before running.
set -u
export LC_ALL=C

usage() {
    cat <<'HELP'
Usage: bash Linux/collect-all.sh [--module NAME]...
       bash Linux/collect-all.sh --check-id ID [--check-id ID]...
       bash Linux/collect-all.sh --list-checks | --list-modules | --help

No arguments: all default checks in the available domain scripts.
--module: default checks in selected modules (filename without .sh).
--check-id: only the specified checks; explicitly naming an opt-in ID enables it.
Module and check-ID selection are mutually exclusive. Duplicate selections run once.
Discovery is offline; listing does not collect assessment evidence.
Output: native check text on stdout, diagnostics and progress on stderr.
Exit: 0 complete/not applicable, 1 incomplete/error, 2 invocation/preflight error.
HELP
}
fail() { printf 'Collector: %s\n' "$*" >&2; exit 2; }
if (( BASH_VERSINFO[0] < 4 )); then fail 'Bash 4 or newer is required.'; fi

# Parse all requested arguments before discovering or executing checks.
requested_modules=()
requested_ids=()
module_count=0
id_count=0
operation=collect
while (( $# )); do
    case $1 in
        --module)
            (( $# >= 2 )) || fail '--module requires a name.'
            [[ $2 =~ ^[a-z][a-z0-9-]*$ ]] || fail "Invalid module name: $2"
            requested_modules+=("$2"); ((module_count+=1)); shift 2 ;;
        --check-id)
            (( $# >= 2 )) || fail '--check-id requires an ID.'
            [[ $2 =~ ^LIN-[A-Z]+-[0-9]{3}$ ]] || fail "Invalid check ID: $2"
            requested_ids+=("$2"); ((id_count+=1)); shift 2 ;;
        --list-checks|--list-modules|--help)
            (( $# == 1 && module_count == 0 && id_count == 0 )) || fail "$1 must be used alone."
            operation=${1#--}; shift ;;
        *) fail "Unknown argument: $1" ;;
    esac
done
(( module_count == 0 || id_count == 0 )) || fail 'Use either --module or --check-id, not both.'
if [[ $operation == help ]]; then usage; exit 0; fi

# Use the collector's own directory, not the caller's working directory.
# Only trusted local domain scripts may be placed in scripts/. Discovery executes
# their --list-checks code. It is not a sandbox for third-party shell scripts.
base=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P) || fail 'Cannot resolve collector directory.'
[[ -d $base/scripts && ! -L $base/scripts ]] || fail 'Expected a local, non-symlink scripts directory.'
shopt -s nullglob
files=("$base"/scripts/*.sh)
[[ ${files[0]+present} ]] || fail 'No domain scripts found.'

# Validate the complete inventory before any evidence collection. No separate
# per-check registry; the domain scripts remain the source of truth.
declare -A paths owners titles modes wanted_modules wanted_ids
modules=()
ids=()
for file in "${files[@]}"; do
    [[ -f $file && -r $file && ! -L $file ]] || fail "Not a readable regular domain script: $file"
    module=${file##*/}; module=${module%.sh}
    [[ $module =~ ^[a-z][a-z0-9-]*$ ]] || fail "Invalid domain filename: $file"
    listing=$("$BASH" "$file" --list-checks) || fail "Discovery failed: $module"
    [[ -n $listing ]] || fail "Empty discovery result: $module"
    modules+=("$module"); paths[$module]=$file
    while IFS= read -r line; do
        # Exactly three nonempty tab-separated fields; don't collapse tabs.
        [[ $line =~ ^(LIN-[A-Z]+-[0-9]{3})$'\t'([^$'\t']+)$'\t'(Default|Opt-in)$ ]] || fail "Malformed discovery row in $module"
        id=${BASH_REMATCH[1]}; title=${BASH_REMATCH[2]}; mode=${BASH_REMATCH[3]}
        [[ ! ${owners[$id]+present} ]] || fail "Duplicate check ID: $id"
        ids+=("$id"); owners[$id]=$module; titles[$id]=$title; modes[$id]=$mode
    done <<< "$listing"
done

for module in ${requested_modules[@]+"${requested_modules[@]}"}; do
    [[ ${paths[$module]+present} ]] || fail "Unknown module: $module"
    wanted_modules[$module]=1
done
for id in ${requested_ids[@]+"${requested_ids[@]}"}; do
    [[ ${owners[$id]+present} ]] || fail "Unknown or manual-only check: $id"
    wanted_ids[$id]=1
done

case $operation in
    list-modules) printf '%s\n' "${modules[@]}"; exit 0 ;;
    list-checks)
        for id in "${ids[@]}"; do
            printf '%s\t%s\t%s\t%s\n' "$id" "${titles[$id]}" "${modes[$id]}" "${owners[$id]}"
        done
        exit 0 ;;
esac
[[ $(uname -s) == Linux ]] || fail 'Linux is required for evidence collection.'

# One invocation per selected check: preserve its native evidence and status,
# isolate unexpected failures, and never fall back to a module's default mode.
selected=()
for id in "${ids[@]}"; do
    module=${owners[$id]}
    if (( id_count > 0 )); then
        [[ ${wanted_ids[$id]+present} ]] || continue
    else
        [[ ${modes[$id]} == Default ]] || continue
        if (( module_count > 0 )); then [[ ${wanted_modules[$module]+present} ]] || continue; fi
    fi
    selected+=("$id")
done
[[ ${selected[0]+present} ]] || fail 'Selection contains no eligible automated checks.'
trap 'printf "Collector interrupted. Evidence may be incomplete.\n" >&2; exit 130' INT
trap 'printf "Collector terminated. Evidence may be incomplete.\n" >&2; exit 143' TERM
printf 'Collector: %s checks selected (of %s discovered in %s modules).\n' "${#selected[@]}" "${#ids[@]}" "${#modules[@]}" >&2
completed=0
incomplete=0
for id in "${selected[@]}"; do
    module=${owners[$id]}
    printf 'Collector: %s / %s\n' "$module" "$id" >&2
    "$BASH" "${paths[$module]}" --check-id "$id"
    rc=$?
    case $rc in
        0) ((completed+=1)) ;;
        1) ((incomplete+=1)) ;;
        130|143) printf 'Collector: interrupted during %s; evidence may be incomplete.\n' "$id" >&2; exit "$rc" ;;
        *) ((incomplete+=1)); printf 'Collector: unexpected exit %s for %s; inspect output; status may be missing.\n' "$rc" "$id" >&2 ;;
    esac
done
printf 'Collector: %s completed/not applicable; %s incomplete/error.\n' "$completed" "$incomplete" >&2
if (( incomplete > 0 )); then exit 1; fi
exit 0
