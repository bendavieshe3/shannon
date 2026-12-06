#!/bin/bash
set -e

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source_dir=$repo/shannon
cli=$repo/bin/shannon
checker=${1:-$source_dir/skills/shannon-supervisor/scripts/check-deploy-drift.sh}
if [[ ! -f "$checker" ]]; then
    printf 'Usage: bash tests/init-cases.sh /path/to/check-deploy-drift.sh\n' >&2
    exit 2
fi
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
project="$scratch/fresh project"
deployed="$project/.claude"
passed=0
failed=0

check() {
    local name=$1
    shift
    if "$@"; then
        printf 'PASS %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL %s\n' "$name" >&2
        failed=$((failed + 1))
    fi
}

mkdir "$project"
preview_is_read_only() {
    local output
    output=$(cd "$project" && "$cli" init --dry-run) &&
        [[ "$output" == *'Would create .claude/'* &&
           "$output" == *'Would install .claude/commands/shannon-setup.md'* &&
           "$output" == *'Would register hooks in .claude/settings.json'* &&
           -z "$(find "$project" -mindepth 1 -print)" ]]
}
check 'dry run previews changes and leaves the target empty' preview_is_read_only

install_and_verify() {
    local output
    output=$("$cli" init "$project") &&
        [[ "$output" == *'Created .claude/'* &&
           "$output" == *'Installed .claude/commands/shannon-setup.md'* &&
           "$output" == *'Registered hooks in .claude/settings.json'* ]] &&
        bash "$checker" "$source_dir" "$deployed"
}
check 'fresh installation passes the deployment drift checker' install_and_verify

verify_hooks() {
    local snippet executable
    for snippet in "$source_dir"/skills/shannon-supervisor/hooks/*.settings.json; do
        jq -e --slurpfile snippet "$snippet" '
            .hooks as $installed |
            all($snippet[0].hooks | to_entries[];
                $installed[.key] == .value)
        ' "$deployed/settings.json" >/dev/null || return 1
    done
    while IFS= read -r executable; do
        [[ -x "$project/$executable" ]] || return 1
    done < <(jq -r '.hooks[][] | .hooks[].command' "$deployed/settings.json")
    [[ "$(jq -r 'has("_comment")' "$deployed/settings.json")" == false ]] &&
        (cd "$project" &&
            printf '{}\n' | .claude/skills/shannon-supervisor/scripts/sessionstart-summary.sh |
            grep -q 'Supervisor: no report has been written yet')
}
check 'all hook snippets are registered once and SessionStart runs' verify_hooks

check_rerun() {
    local output
    output=$(cd "$project" && "$cli" init) &&
        [[ "$output" == 'Shannon is already initialised.' ]] &&
        cmp -s "$scratch/settings.before" "$deployed/settings.json"
}
cp -p "$deployed/settings.json" "$scratch/settings.before"
check 'second run is a no-op' check_rerun

jq '.permissions = {deny: ["Write"]}' "$deployed/settings.json" > "$scratch/settings.before"
cat "$scratch/settings.before" > "$deployed/settings.json"
check 'rerun preserves unrelated settings' check_rerun

# A regular file conflict or settings conflict should prevent all planned writes.
conflicting="$scratch/conflicting project"
mkdir -p "$conflicting/.claude/commands"
printf 'custom command\n' > "$conflicting/.claude/commands/shannon-setup.md"
reject_conflict() {
    local output rc=0
    output=$("$cli" init "$conflicting" 2>&1) || rc=$?
    [[ "$rc" == 1 && "$output" == *'File conflict at .claude/commands/shannon-setup.md'* &&
       "$(cat "$conflicting/.claude/commands/shannon-setup.md")" == 'custom command' &&
       ! -e "$conflicting/.claude/commands/feature-create.md" &&
       ! -e "$conflicting/.claude/guides" && ! -e "$conflicting/.claude/settings.json" ]]
}
check 'a conflicting command leaves the project untouched' reject_conflict

settings_project="$scratch/existing settings"
mkdir -p "$settings_project/.claude"
printf '{"permissions":{"deny":["Write"]}}\n' > "$settings_project/.claude/settings.json"
reject_settings() {
    local output rc=0
    output=$("$cli" init "$settings_project" 2>&1) || rc=$?
    [[ "$rc" == 1 && "$output" == *'Existing .claude/settings.json lacks'* &&
       "$(cat "$settings_project/.claude/settings.json")" == '{"permissions":{"deny":["Write"]}}' &&
       ! -e "$settings_project/.claude/commands" ]]
}
check 'existing settings with unwired hooks are preserved' reject_settings

linked="$scratch/linked project"
external="$scratch/external directory"
mkdir "$linked" "$external"
ln -s "$external" "$linked/.claude"
reject_symlink() {
    local output rc=0
    output=$("$cli" init "$linked" 2>&1) || rc=$?
    [[ "$rc" == 1 && "$output" == *'Symbolic link at .claude'* &&
       -z "$(find "$external" -mindepth 1 -print)" ]]
}
check 'a symlinked deployment leaves its destination untouched' reject_symlink

mkdir "$scratch/link bin" "$scratch/link failure"
cat > "$scratch/link bin/ln" <<'EOF'
#!/bin/bash
exit 1
EOF
chmod +x "$scratch/link bin/ln"
explain_link_failure() {
    local output rc=0
    output=$(PATH="$scratch/link bin:$PATH" "$cli" init "$scratch/link failure" 2>&1) || rc=$?
    [[ "$rc" == 1 && "$output" == *'Could not publish .claude/'*'with a hard link'* &&
       -z "$(find "$scratch/link failure" -type f -print)" ]] &&
        "$cli" init "$scratch/link failure" >/dev/null &&
        bash "$checker" "$source_dir" "$scratch/link failure/.claude"
}
check 'hard-link failure reports the blocked path, cleans up and permits retry' explain_link_failure

rm "$deployed/commands/shannon-setup.md"
recover_missing_file() {
    local output
    output=$("$cli" init "$project") &&
        [[ "$output" == *'Installed .claude/commands/shannon-setup.md'* ]] &&
        cmp -s "$scratch/settings.before" "$deployed/settings.json" &&
        bash "$checker" "$source_dir" "$deployed"
}
check 'a retry repairs a missing file without replacing settings' recover_missing_file

printf 'passed=%s failed=%s\n' "$passed" "$failed"
[[ "$failed" == 0 ]]
