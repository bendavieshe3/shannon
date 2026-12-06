#!/bin/bash
set -e

example=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
app=$example/bin/pack-list
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
passed=0
failed=0

expect() {
    local name=$1 status=$2 stdout=$3 stderr=$4 rc=0
    shift 4
    "$app" "$@" > "$scratch/stdout" 2> "$scratch/stderr" || rc=$?
    printf '%s' "$stdout" > "$scratch/expected-out"
    printf '%s' "$stderr" > "$scratch/expected-err"

    if [[ "$rc" == "$status" ]] &&
        cmp -s "$scratch/stdout" "$scratch/expected-out" &&
        cmp -s "$scratch/stderr" "$scratch/expected-err"; then
        printf 'PASS %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL %s (expected exit %s, got %s)\n' "$name" "$status" "$rc" >&2
        diff -u "$scratch/expected-out" "$scratch/stdout" || true
        diff -u "$scratch/expected-err" "$scratch/stderr" || true
        failed=$((failed + 1))
    fi
}

expect 'AC1 lists only pending items in order' 0 $'Water bottle\nSpare socks\n' '' \
    "$example/fixtures/weekend.tsv"
printf 'pending\tCamp mug' > "$scratch/without final newline.tsv"
expect 'AC1 handles spaces in the path and a final row without a newline' 0 $'Camp mug\n' '' \
    "$scratch/without final newline.tsv"

: > "$scratch/empty.tsv"
printf 'packed\tMap\n' > "$scratch/packed.tsv"
expect 'AC2 empty file returns no rows' 0 '' '' "$scratch/empty.tsv"
expect 'AC2 all packed returns no rows' 0 '' '' "$scratch/packed.tsv"

printf 'pending\tMap\nunknown\tTorch\n' > "$scratch/invalid.tsv"
expect 'AC3 bad status gives the line and no partial list' 2 '' \
    $'pack-list: invalid record on line 2\n' "$scratch/invalid.tsv"
printf 'pending\t\n' > "$scratch/no item.tsv"
expect 'AC3 rejects a missing item name' 2 '' \
    $'pack-list: invalid record on line 1\n' "$scratch/no item.tsv"
printf 'pending\tMap\textra\n' > "$scratch/extra column.tsv"
expect 'AC3 rejects extra columns' 2 '' \
    $'pack-list: invalid record on line 1\n' "$scratch/extra column.tsv"

expect 'AC4 reports a missing input file' 2 '' \
    "pack-list: cannot read checklist $scratch/missing.tsv"$'\n' "$scratch/missing.tsv"
expect 'AC4 gives usage when the path is omitted' 2 '' $'Usage: pack-list <checklist.tsv>\n'

printf 'passed=%s failed=%s\n' "$passed" "$failed"
[[ "$failed" == 0 ]]
