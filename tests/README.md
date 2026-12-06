# tests/

Case scripts for the executables Shannon ships. These implement the *Shipped-executable test* level in `docs/development_guide.md` § Testing Strategy. Run the relevant cases before committing a change to the script they cover. The scripts also run as part of the CI matrix and stay in the repository.

Each script works in a new temporary directory, so it neither reads nor changes this checkout's `docs/` or `.claude/`. Each one prints one `PASS` or `FAIL` line per case, then a `passed=N failed=M` total, and exits non-zero if any case failed. Run them from the repository root. You need `bash`, `jq` and `git`.

## Run the whole suite

Install ShellCheck 0.11.0 alongside the test dependencies, then run `bash tests/run-all.sh`. The runner checks Bash syntax and lints the project's shell scripts, including command files without a `.sh` extension. It then runs the supervisor, deployment drift, bootstrap and example suites. The **Shell suite** GitHub Actions matrix runs it on Linux and macOS.

## Run individual suites

| Script | Covers | Cases |
|---|---|---|
| `supervisor/writeguard-cases.sh` | `scripts/pretool-writeguard.sh` | Inert outside scope; relative and absolute paths into the report directory; nested worktree; the knowledge-index exception; refusal of other project files, paths outside the project, the prefix trick, `..` escapes; NotebookEdit's `notebook_path`; reads pass. Every case runs in a project path containing a space |
| `supervisor/stop-precompact-cases.sh` | `scripts/stop-flushcheck.sh`, `scripts/precompact-marker.sh` | Per-run directories: block once with fragments and no report; `stop_hook_active`; a same-day rerun ignores the earlier report; PreCompact marks only the open run; runs older than 24 hours ignored; a report directory containing a space |
| `supervisor/cadence-run-cases.sh` | `scripts/cadence-run.sh` | Uses a fake `claude`, so no model runs. Failed run (branch deleted, attempt recorded); throttled retry; successful run commits only the report and index; state fields; a report without an index is still committed |
| `supervisor/sessionstart-summary-cases.sh` | `scripts/sessionstart-summary.sh` | Configured report path, clean and partial reports, same-day report selection, older report format and mute setting |
| `supervisor/check-deploy-drift-cases.sh` | `scripts/check-deploy-drift.sh` | Copies the shipping tree into a fixture deployment, then checks drift in commands, guides, skills and hook files. Also covers generated files, case-only changes, paths with spaces, type changes and invalid inputs. The Deployment drift fixture job runs this same script on GitHub |
| `init-cases.sh` | `bin/shannon init` | Initialises a project in a temporary path containing spaces and runs the deployment drift checker. Also verifies dry run, hook registration, safe reruns, conflicts and recovery of a missing file |

```bash
bash tests/supervisor/writeguard-cases.sh
bash tests/supervisor/stop-precompact-cases.sh
bash tests/supervisor/cadence-run-cases.sh
bash tests/supervisor/sessionstart-summary-cases.sh
bash tests/supervisor/check-deploy-drift-cases.sh
bash tests/init-cases.sh
```

The bootstrap cases use the drift checker from the source tree by default. To test against a checker from another revision, pass its script path as the first argument.

`posttool-auditlog.sh` was tested when it was built. Those cases are recorded in TASK-017. Add a case script here before changing it.
