#!/bin/bash
set -euo pipefail
shopt -s nullglob

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
if (( $# > 1 )); then
    printf 'Usage: bash tests/run-all.sh [directory-with-pinned-tool-checkouts]\n' >&2
    exit 2
fi
fallback=${1:-}
if [[ -n "$fallback" ]]; then
    fallback=$(cd "$fallback" && pwd)
fi
for dependency in git jq shellcheck; do
    command -v "$dependency" >/dev/null ||
        { printf 'Missing test dependency: %s\n' "$dependency" >&2; exit 2; }
done

scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cp -R "$repo/shannon" "$repo/tests" "$scratch/"
for directory in bin examples; do
    if [[ -d "$repo/$directory" ]]; then
        cp -R "$repo/$directory" "$scratch/"
    fi
done
cd "$scratch"

# While the feature branches are pending, fill gaps from pinned checkouts.
# Use the source revision under test for every path it already provides.
copy_missing() {
    local from=$1 path=$2
    if [[ ! -e "$path" ]]; then
        mkdir -p -- "${path%/*}"
        cp -pR -- "$fallback/$from/$path" "$path"
    fi
}

if [[ -n "$fallback" ]]; then
    copy_missing drift shannon/skills/shannon-supervisor/scripts/check-deploy-drift.sh
    copy_missing drift tests/supervisor/check-deploy-drift-cases.sh
    copy_missing bootstrap bin/shannon
    copy_missing bootstrap tests/init-cases.sh
    copy_missing example examples/pack-list
    copy_missing example tests/example-feature-cycle.sh
fi

script_dirs=(shannon tests)
for directory in bin examples; do
    if [[ -d "$directory" ]]; then
        script_dirs+=("$directory")
    fi
done

printf 'Checking Bash syntax and running ShellCheck\n'
find "${script_dirs[@]}" -type f \( -name '*.sh' -o -path 'bin/*' -o -path 'examples/*/bin/*' \) -print0 > shell-scripts
while IFS= read -r -d '' script; do
    bash -n "$script"
done < shell-scripts
xargs -0 shellcheck < shell-scripts

for suite in tests/supervisor/*-cases.sh tests/init-cases.sh tests/example-feature-cycle.sh; do
    if [[ -f "$suite" ]]; then
        printf '\nRunning %s\n' "$suite"
        bash "$suite"
    fi
done
