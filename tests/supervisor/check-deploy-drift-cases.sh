#!/bin/bash
set -e

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
source_dir=$repo/shannon
checker=$source_dir/skills/shannon-supervisor/scripts/check-deploy-drift.sh
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
deployed="$scratch/fixture project/.claude"
passed=0
failed=0

expect() {
    local name=$1 status=$2 expected=$3 output rc=0
    shift 3
    output=$(bash "$checker" "$@" 2>&1) || rc=$?
    if [[ "$rc" == "$status" && "$output" == "$expected" ]]; then
        printf 'PASS %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL %s (expected exit %s, got %s)\nExpected:\n%s\nActual:\n%s\n' \
            "$name" "$status" "$rc" "$expected" "$output"
        failed=$((failed + 1))
    fi
}

mkdir -p "$deployed"
cp -R "$source_dir"/{commands,skills,guides} "$deployed/"
expect 'fresh copy of the full framework' 0 'No Shannon deployment drift.' "$source_dir" "$deployed"

mkdir -p "$deployed/.shannon-backup" "$deployed/supervisor" "$deployed/agents"
printf 'fixture\n' > "$deployed/.shannon-backup/feature-create.md"
printf 'fixture\n' > "$deployed/.shannon-version"
printf 'fixture\n' > "$deployed/.shannon-manifest"
printf '{}\n' > "$deployed/settings.json"
printf '{}\n' > "$deployed/shannon-supervisor.json"
printf '{}\n' > "$deployed/supervisor/state.json"
printf 'fixture\n' > "$deployed/agents/local.md"
printf 'fixture\n' > "$deployed/skills/shannon-supervisor/audit.log"
expect 'setup metadata and runtime files are outside the comparison' 0 \
    'No Shannon deployment drift.' "$source_dir" "$deployed"

rm "$deployed/commands/feature-create.md"
printf 'fixture\n' > "$deployed/commands/local command.md"
printf 'fixture\n' > "$deployed/guides/.local.md"
printf '\nfixture\n' >> "$deployed/guides/shannon_overview.md"
rm "$deployed/skills/shannon-supervisor/hooks/stop.settings.json"
printf '\n' >> "$deployed/skills/shannon-supervisor/scripts/precompact-marker.sh"
expect 'missing, extra and changed files are reported together' 1 \
    "$(cat <<'EOF'
MISSING commands/feature-create.md
EXTRA commands/local\ command.md
EXTRA guides/.local.md
CHANGED guides/shannon_overview.md
MISSING skills/shannon-supervisor/hooks/stop.settings.json
CHANGED skills/shannon-supervisor/scripts/precompact-marker.sh
EOF
)" "$source_dir" "$deployed"

# Use a small synthetic source to make structural differences easy to assert.
source_fixture="$scratch/source fixture"
structural="$scratch/structural/.claude"
mkdir -p "$source_fixture"/{commands,guides,skills/demo} "$structural"/{commands,skills/demo}
printf 'same bytes\n' > "$source_fixture/skills/demo/SKILL.md"
cp "$source_fixture/skills/demo/SKILL.md" "$structural/skills/demo/skill.md"
printf 'guide\n' > "$source_fixture/guides/START.md"
printf 'command\n' > "$source_fixture/commands/linked.md"
ln -s "$source_fixture/commands/linked.md" "$structural/commands/linked.md"
printf 'extra\n' > "$structural/skills/demo/extra.md"
expect 'missing tree, case-only rename and symlink replacement' 1 \
    "$(cat <<'EOF'
CHANGED commands/linked.md
MISSING guides/START.md
MISSING skills/demo/SKILL.md
EXTRA skills/demo/extra.md
EXTRA skills/demo/skill.md
EOF
)" "$source_fixture" "$structural"

mkdir -p "$structural/guides/START.md"
expect 'directory replacing a file is changed' 1 \
    "$(cat <<'EOF'
CHANGED commands/linked.md
CHANGED guides/START.md
MISSING skills/demo/SKILL.md
EXTRA skills/demo/extra.md
EXTRA skills/demo/skill.md
EOF
)" "$source_fixture" "$structural"

expect 'missing deploy root is an input error' 2 \
    'ERROR The deployment directory does not exist.' "$source_fixture" "$scratch/absent"
expect 'incomplete source root is an input error' 2 \
    'ERROR The Shannon source directory must contain commands/.' "$scratch" "$deployed"
expect 'wrong argument count is an input error' 2 \
    'Usage: check-deploy-drift.sh <shannon-source-dir> <deployed-.claude-dir>' "$source_dir"

printf 'passed=%s failed=%s\n' "$passed" "$failed"
[[ "$failed" == 0 ]]
