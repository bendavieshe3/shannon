#!/bin/bash
set -e

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
drift_script=skills/shannon-supervisor/scripts/check-deploy-drift.sh
bootstrap=${1:-$repo/bin/shannon}
checker=${2:-$repo/shannon/$drift_script}
if [[ ! -f "$bootstrap" || ! -f "$checker" ]]; then
    printf 'Usage: bash tests/example-feature-cycle.sh [path/to/shannon] [path/to/check-deploy-drift.sh]\n' >&2
    exit 2
fi

scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
framework=$scratch/framework
project="$scratch/pack list example"

# Use this revision's framework files with the supplied tools, then deploy to a
# disposable copy of the example so the checkout never gains a .claude directory.
mkdir -p "$framework/bin"
cp -R "$repo/shannon" "$framework/shannon"
cp "$bootstrap" "$framework/bin/shannon"
cp "$checker" "$framework/shannon/$drift_script"
chmod +x "$framework/bin/shannon" "$framework/shannon/$drift_script"
cp -R "$repo/examples/pack-list" "$project"

bash "$framework/bin/shannon" init "$project"
bash "$framework/shannon/$drift_script" "$framework/shannon" "$project/.claude"
bash "$project/tests/pack-list-cases.sh"
