# Shannon

**A development framework for AI-assisted software projects with Claude Code.**

Shannon is a workflow and documentation system for solo developers and knowledge workers building software with AI. It takes the context-management burden off the developer by providing a structured documentation system, Feature-led delivery, and explicit human review gates at the highest-leverage moments.

The framework is plain Markdown. No build step. No runtime. Nothing to install but the files themselves.

## When to Use Shannon

Shannon is optional. It suits standalone projects with no upstream requirements owner. A project whose requirements are owned and accepted elsewhere does not need it.

## Quick Start

### Bootstrap a New Project

You need Git and Claude Code for project setup. The optional bootstrap uses Bash, `jq` and a filesystem that supports hard links. On this repository's GitHub page, select **Code** and copy the HTTPS clone URL. Replace `PASTE_CLONE_URL_HERE` and run the block from the directory where you want to keep the clone and your new project. Choose unused names for both directories.

```bash
git clone "PASTE_CLONE_URL_HERE" shannon-framework &&
  mkdir my-project
```

To install with the bootstrap, run:

```bash
mkdir -p my-project &&
  ./shannon-framework/bin/shannon init my-project &&
  (cd shannon-framework/shannon && pwd)
```

The bootstrap copies skills, commands and guides into `.claude/`, registers the supervisor hooks in `.claude/settings.json` and lists the paths it creates. The final line prints the Shannon source directory for setup and updates. Use `./shannon-framework/bin/shannon init --dry-run my-project` to preview the operation without writes. With no target argument, the command uses your current directory.

Running the command again with the same source leaves matching files and settings as they are. If a framework file differs or an existing settings file lacks Shannon's hook registrations, the bootstrap reports the conflict and leaves the project untouched.

To copy the files yourself into the fresh project, use the following command in place of the bootstrap. This route also works on filesystems without hard-link support.

```bash
mkdir -p my-project/.claude &&
  cp -R shannon-framework/shannon/commands shannon-framework/shannon/guides \
    shannon-framework/shannon/skills my-project/.claude/ &&
  (cd shannon-framework/shannon && pwd)
```

### Set Up the Project and Capture the First Feature

Open Claude Code in `my-project` and run the setup command.

```text
/shannon-setup
```

Give Claude the source path printed above if prompted. Setup creates six draft project documents under `docs/`, adds project guidance in `CLAUDE.md` and records the installed version. Answer the opening questions about the problem you want to solve, who will use the project and what it should do.

When setup finishes, open `docs/vision.md` and check that it describes the project you intend to build. Run `/document-review vision.md` to review and approve it, then capture one small capability with `/feature-create`, for example `/feature-create Export the reading list as CSV`.

Use the Feature ID returned by that command in the rest of the workflow. The examples below use `FEAT-001`.

```text
/feature-elaborate FEAT-001
/feature-plan FEAT-001
/feature-implement FEAT-001
/feature-review FEAT-001
```

In elaboration, approve the requirements. In planning, approve the approach. After implementation, use the delivery evidence and independent review to decide whether to accept the Feature.

### Check and Update an Installation

From the parent directory used above, compare your deployed files with your current Shannon clone.

```bash
bash shannon-framework/shannon/skills/shannon-supervisor/scripts/check-deploy-drift.sh \
  shannon-framework/shannon my-project/.claude
```

The check reports `MISSING`, `EXTRA` and `CHANGED` paths relative to `.claude/`. It compares file names and contents under `commands/`, `guides/` and `skills/`, including the shipped hook scripts and registration snippets. A project command or skill in those directories counts as extra and may be intentional. Generated settings, backups, manifests and the supervisor audit log are outside the comparison. Exit status `0` means the files match, `1` means differences were found, and `2` means the comparison could not complete.

To update, pull the source clone and run `/shannon-update <source-path>` from Claude Code in your project, replacing `<source-path>` with the printed path. The command shows what's changed since your installed version, asks before replacing customised framework files and backs up files it overwrites.

## What Shannon Provides

### Six Mandated Documents

| Document | Purpose |
|---|---|
| **vision.md** | Problem, vision, principles, target users, success metrics |
| **technology_stack.md** | Languages, frameworks, infrastructure, and why |
| **conceptual_design.md** | Domain entities, business rules, key workflows |
| **technical_design.md** | Architecture, data model, API design, key algorithms |
| **development_guide.md** | Code style, testing, git, build, CI/CD, environment |
| **ux_guide.md** | Design principles, components, accessibility |

Documents form an explicit **authority graph** — lower documents must enable higher ones.

### Features Carry Human Gates; Execution Aids Are Optional

Features are persistent product capabilities with human requirements, approach and delivery gates. Epics, Tasks and Spikes remain available as optional execution aids, without mandatory human gates or a fixed status sequence.

Everything extends traceably from the Vision through relevant governing documents and Features to implementation, verification and independent review. Agents choose decomposition and execution; no child hierarchy or replacement work-order layer is required. Existing identifiers and history remain intact.

### Three Quality Gates

The human approves Feature requirements/acceptance criteria (Gate 1), approach/consequential trade-offs (Gate 2), and delivered capability against evidence (Gate 3). Vision and consequential changes to approved meaning remain human-owned. Agents maintain factual documentation and execution plans within approved intent. Independent technical review remains distinct from implementation, merge and human acceptance.

### Lightweight Idea Capture

`docs/scratchpad.md` takes one-line ideas that aren't ready to be work items. `/scratchpad-add` captures one; `/scratchpad-process` acts on, promotes, files or drops each item and keeps a trail under § Processed.

### Commands + Skills + Subagents

- **Commands** — Thin entry points (`/shannon-setup`, `/[type]-[verb]`, `/document-[verb]`, `/scratchpad-[verb]`, `/shannon-report`, `/shannon-goal`)
- **Skills** — Reusable framework logic with templates (`project-setup`, `project-documentation`, `work-items`, `shannon-supervisor`)
- **Subagents** — Optional, separately authorised help; independent review must come from someone who did not implement the change

## Repository Structure

```
shannon/                       # Deployable source
├── commands/                  # Thin slash commands
├── skills/                    # Framework logic + templates
│   ├── project-setup/
│   ├── project-documentation/
│   ├── work-items/
│   └── shannon-supervisor/
└── guides/                    # User-facing documentation

docs/                          # Shannon's own documentation (dogfooding)
spikes/                        # Disposable exploratory work
```

## Target Users

### Architect Dev

You arrive with a formed product vision and want faithful implementation. Shannon ensures the AI reads your conceptual design, respects future requirements you've anticipated, and maintains alignment throughout development.

### Gardener Dev

You're exploring the problem space iteratively. Shannon keeps documentation coherent as your understanding evolves, and helps you notice when your evolving vision contradicts earlier work.

Both personas share one thing: you don't want to read or review code. The framework's job is to make AI implementation trustworthy enough that code review is the exception, not the norm.

## Why "Shannon"?

Named after **Claude Shannon** (1916–2001), the father of information theory. Shannon's groundbreaking work on efficient information transmission directly mirrors this framework's approach to AI context management:

- **Shannon's theory**: How to transmit maximum information with minimum bandwidth, despite noise
- **Shannon framework**: How to provide maximum context to AI with minimum overhead, despite long-running projects

Shannon (the person) proved you can communicate perfectly despite noise if you structure information correctly. Shannon (the framework) bets you can develop perfectly despite context limits if you structure documentation and workflow correctly.

## Learn More

- **Worked Feature cycle** — [Pack List](examples/pack-list/README.md) follows a runnable Feature from requirements through review and acceptance.
- **Complete walkthrough** — `shannon/guides/shannon_overview.md`
- **Command reference** — `shannon/commands/README.md`
- **Skill definitions** — `shannon/skills/*/SKILL.md`
- **Example application** — `docs/` (Shannon's own dogfood documentation)

## License

MIT License — see [LICENSE](LICENSE) for details. Shannon is free and open source.
