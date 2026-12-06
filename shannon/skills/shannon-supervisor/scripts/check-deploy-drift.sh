#!/bin/bash
# Compare Shannon's copied files with a deployment without modifying either tree.

usage() {
    printf 'Usage: %s <shannon-source-dir> <deployed-.claude-dir>\n' "${0##*/}"
}

error() {
    printf 'ERROR %s\n' "$1" >&2
    exit 2
}

if [[ "$#" == 1 && "$1" == --help ]]; then
    usage
    exit 0
fi
if [[ "$#" != 2 ]]; then
    usage >&2
    exit 2
fi

source_root=$1
deploy_root=$2
[[ -d "$source_root" ]] || error 'The Shannon source directory does not exist.'
[[ -d "$deploy_root" ]] || error 'The deployment directory does not exist.'
[[ -r "$deploy_root" && -x "$deploy_root" ]] || error 'Could not read the deployment directory.'

export LC_ALL=C
shopt -s dotglob nullglob
drift=0

report() {
    printf '%s %q\n' "$1" "$2"
    drift=1
}

compare_entry() {
    local source=$1 deployed=$2 relative=$3
    local source_dir='' deployed_dir=''

    if [[ -n "$source" && ( -L "$source" || ( ! -d "$source" && ! -f "$source" ) ) ]]; then
        error "Unsupported source entry: $relative"
    fi
    if [[ -d "$source" ]]; then
        source_dir=$source
    fi
    if [[ ! -L "$deployed" && -d "$deployed" ]]; then
        deployed_dir=$deployed
    fi

    if [[ -n "$source" && -n "$deployed" ]] &&
        { [[ -L "$deployed" ]] || [[ -n "$source_dir" && -z "$deployed_dir" ]] ||
          [[ -z "$source_dir" && ! -f "$deployed" ]]; }; then
        report CHANGED "$relative"
    elif [[ -n "$source_dir" || -n "$deployed_dir" ]]; then
        compare_directory "$source_dir" "$deployed_dir" "$relative"
    elif [[ -z "$source" ]]; then
        if [[ "$relative" != skills/shannon-supervisor/audit.log ]]; then
            report EXTRA "$relative"
        fi
    elif [[ -z "$deployed" ]]; then
        report MISSING "$relative"
    else
        cmp -s -- "$source" "$deployed"
        case $? in
            0) ;;
            1) report CHANGED "$relative" ;;
            *) error "Could not compare $relative" ;;
        esac
    fi
}

compare_directory() {
    local source_dir=$1 deployed_dir=$2 relative=$3
    local -a source_entries=() deployed_entries=()
    local i=0 j=0 source deployed source_name deployed_name

    if [[ -n "$source_dir" ]]; then
        [[ -r "$source_dir" && -x "$source_dir" ]] || error "Could not read source $relative"
        source_entries=("$source_dir"/*)
    fi
    if [[ -n "$deployed_dir" ]]; then
        [[ -r "$deployed_dir" && -x "$deployed_dir" ]] || error "Could not read deployment $relative"
        deployed_entries=("$deployed_dir"/*)
    fi

    # Merge the two sorted directory listings to preserve exact filename case.
    while (( i < ${#source_entries[@]} || j < ${#deployed_entries[@]} )); do
        source=${source_entries[i]}
        deployed=${deployed_entries[j]}
        source_name=${source##*/}
        deployed_name=${deployed##*/}
        if [[ -z "$deployed" || ( -n "$source" && "$source_name" < "$deployed_name" ) ]]; then
            compare_entry "$source" "" "$relative/$source_name"
            i=$((i + 1))
        elif [[ -z "$source" || "$deployed_name" < "$source_name" ]]; then
            compare_entry "" "$deployed" "$relative/$deployed_name"
            j=$((j + 1))
        else
            compare_entry "$source" "$deployed" "$relative/$source_name"
            i=$((i + 1))
            j=$((j + 1))
        fi
    done
}

for directory in commands guides skills; do
    [[ -d "$source_root/$directory" && ! -L "$source_root/$directory" ]] ||
        error "The Shannon source directory must contain $directory/."
done

for directory in commands guides skills; do
    deployed=
    for entry in "$deploy_root"/*; do
        if [[ "${entry##*/}" == "$directory" ]]; then
            deployed=$entry
            break
        fi
    done
    compare_entry "$source_root/$directory" "$deployed" "$directory"
done

if [[ "$drift" == 0 ]]; then
    printf 'No Shannon deployment drift.\n'
fi
exit "$drift"
