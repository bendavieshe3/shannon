#!/bin/bash
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
hook=$repo/shannon/skills/shannon-supervisor/scripts/sessionstart-summary.sh
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
project="$scratch/fixture project"
reports="$project/docs/my reports"
mkdir -p "$reports" "$project/.claude/supervisor"
printf '{"report_directory":"docs/my reports"}\n' > "$project/.claude/shannon-supervisor.json"
passed=0
failed=0

expect() {
    local name=$1 expected=$2 output
    if output=$(cd "$project" && printf '{}\n' | bash "$hook") &&
        [[ "$(printf '%s\n' "$output" | sed -E 's/ \([0-9]+ day\(s\) old\)//')" == "$expected" ]]; then
        printf 'PASS %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL %s (got %s)\n' "$name" "$output" >&2
        failed=$((failed + 1))
    fi
}

expect 'no report uses the configured directory' \
    'Supervisor: no report has been written yet under docs/my reports/. Run /shannon-report to generate one.'
cat > "$reports/report-2025-01-01.md" <<'EOF'
**Findings:** 0  ·  **Stuck or stale items:** 0  ·  **Push lag:** 0 commit(s) ahead of remote
**Checkers run:** 3 of 3
EOF
expect 'clean report is explicit' 'Supervisor report 2025-01-01: 0 findings, 0 stuck, push lag 0. 3 of 3 checkers ran cleanly; nothing surfaced.'

cat > "$reports/report-2025-01-01-2.md" <<'EOF'
**Findings:** 7  ·  **Stuck or stale items:** 1  ·  **Push lag:** 4 commit(s) ahead of remote
**By category:** Drift 2  ·  Gap 3  ·  Internal contradiction 0  ·  Strength 2
**Checkers run:** 2 of 3
EOF
expect 'newest same-day report leads with Drift and flags partial coverage' \
    'Supervisor report 2025-01-01: Drift 2 · 1 stuck · push lag 4 (of 7 findings total).'$'\n''Note: only 2 of 3 checkers ran — this is a partial run.'

cat > "$reports/report-2025-01-02.md" <<'EOF'
**Findings:** 5  ·  **Stuck or stale items:** 0  ·  **Push lag:** 1 commit(s) ahead of remote
**Checkers run:** 3 of 3
EOF
expect 'legacy report uses total and spells out missing breakdown' \
    'Supervisor report 2025-01-02: 5 findings, 0 stuck, push lag 1. Per-category breakdown unavailable (report predates the by-category header line).'

printf '{"mute_session_start":true}\n' > "$project/.claude/supervisor/state.json"
expect 'mute suppresses the summary' ''

printf 'passed=%s failed=%s\n' "$passed" "$failed"
[[ "$failed" == 0 ]]
