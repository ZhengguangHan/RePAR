# RePAR — AI-Assisted Development Toolkit

A structured framework and installer for AI-assisted development with Cursor IDE and Claude Code. RePAR provides reusable agent definitions, skills, slash commands, orchestration rules, and technology-specific rule templates.

RePAR stands for **Research → Plan → Action → Review** — a disciplined workflow that prevents vibe coding and keeps AI-assisted development on track.

This repository is a toolkit and template source, not a compilable application. There are no build, test, or lint commands for the repository itself.

## Overview

The repository is organized around four installable building blocks:

- `agents/` for role-based agent definitions such as planner, architect, TDD, QA, and documentation
- `skills/` for reusable workflows and reference packs that extend agent capabilities
- `commands/` for slash commands that standardize repeatable development workflows
- `rules/AGENTS.md` for agent orchestration guidance that can be copied into target projects

It also includes technology-specific Cursor rule sets under `cursorrules/` and example guidance files.

## Repository Structure

```text
RePAR/
├── skills/                           # Reusable skills, workflows, and packaged outputs
│   ├── action/                       # Execute saved implementation plans
│   ├── agent-browser/                # Browser automation workflow
│   ├── dotnet-coding-standards/      # .NET/C# standards and examples
│   ├── frontend-design/              # Frontend design guidance
│   ├── plan/                         # Saved implementation plan workflow
│   ├── research/                     # Read-only feature/codebase research
│   ├── skill-creator/                # Skill authoring guidance
│   ├── spec-driven-development/      # ATDD/BDD workflow and templates
│   └── test-driven-development/      # Test-driven development workflow
├── agents/                           # Installable agent definitions
│   ├── architect.md
│   ├── code-reviewer.md
│   ├── doc-updater.md
│   ├── e2e-runner.md
│   ├── planner.md
│   ├── product-manager.md
│   ├── qa-engineer.md
│   ├── refactor.md
│   └── tdd.md
├── commands/                         # Claude/Cursor slash commands
│   ├── action.md
│   ├── add-documentation.md
│   ├── code-review.md
│   ├── debug-issue.md
│   ├── init.md
│   ├── optimize-performance.md
│   ├── plan.md
│   ├── refactor-code.md
│   ├── repar.md
│   ├── research.md
│   └── run-all-tests-and-fix.md
├── cursorrules/                       # Technology-specific rule packs
│   ├── decompile/
│   ├── dotnet/.cursor/rules/
│   ├── frontend/.cursorrules
│   ├── generate-cursorrule-guideline.md
│   └── rules-for-ai.md
├── rules/
│   └── AGENTS.md                     # Installable agent orchestration guide
├── AGENTS-example.md                 # Example project-specific orchestration file
├── BestPracticeToWriteCursorRuleOrMarkDown.md
├── CLAUDE.md                         # Repository maintenance guidance
├── git-commit-guideline.md
├── install.sh                        # Interactive installer (macOS/Linux)
├── install.ps1                       # Interactive installer (Windows)
└── README.md
```

## Main Components

### Agents

The `agents/` directory contains Markdown-based agent definitions with role-specific instructions:

| Agent | Purpose |
| ----- | ------- |
| `planner` | Create actionable implementation plans before coding |
| `architect` | Evaluate architecture, trade-offs, and system design |
| `tdd` | Enforce test-first development for features and bug fixes |
| `code-reviewer` | Review changes for correctness, risk, and maintainability |
| `qa-engineer` | Design test strategy and improve test coverage |
| `e2e-runner` | Drive end-to-end and browser-based validation |
| `refactor` | Clean up dead code, duplicates, and structural issues |
| `doc-updater` | Refresh documentation and codemaps after changes |
| `product-manager` | Clarify requirements, user stories, and business intent |

The installable orchestration rules for these agents live in `rules/AGENTS.md`.

### Skills

All folders in `skills/` are skill packages with a `SKILL.md` entry point plus supporting templates, scripts, or references.

| Skill | Purpose |
| ----- | ------- |
| `action` | Execute a saved implementation plan in controlled batches |
| `agent-browser` | Browser testing and automation workflows |
| `dotnet-coding-standards` | .NET/C# conventions, patterns, and examples |
| `frontend-design` | High-quality frontend UI design guidance |
| `plan` | Create saved implementation plans in `docs/plans/` |
| `research` | Read-only feature and codebase discovery workflow |
| `skill-creator` | Guidance for creating new reusable skills |
| `spec-driven-development` | Specification-first ATDD/BDD workflow |
| `test-driven-development` | Test-driven development workflow and references |

### Commands

The `commands/` directory contains reusable slash-command definitions for common workflows:

| Command | Purpose |
| ------- | ------- |
| `/init` | Discover project context and working conventions |
| `/research` | Investigate a feature area before implementation |
| `/plan` | Create a saved implementation plan |
| `/action` | Execute a saved plan step by step |
| `/repar` | Run a structured research-to-verification workflow |
| `/code-review` | Perform a structured review |
| `/add-documentation` | Generate or improve documentation |
| `/debug-issue` | Investigate and troubleshoot issues systematically |
| `/optimize-performance` | Review and improve performance |
| `/refactor-code` | Guide a refactoring workflow |
| `/run-all-tests-and-fix` | Run available tests and work through failures |

### Cursor Rules

The `cursorrules/` directory contains technology-specific rule packs and related references:

- `cursorrules/dotnet/.cursor/rules/` contains `.mdc` rules for API design, code style, code review, documentation, error handling, naming conventions, performance, security, testing, and commit guidance.
- `cursorrules/frontend/.cursorrules` provides frontend-focused development guidance.
- `cursorrules/decompile/` includes decompile helper scripts and reference material.
- `cursorrules/generate-cursorrule-guideline.md` documents how to write new Cursor rules effectively.

### Workflow References

- `rules/AGENTS.md` is the installable agent orchestration guide.
- `AGENTS-example.md` is a realistic example of how an orchestration file can look in an actual project.
- `BestPracticeToWriteCursorRuleOrMarkDown.md` captures writing guidance for rules and Markdown assets.

## Installation

Two interactive installers are provided — one for each platform:

| Platform | Script |
| -------- | ------ |
| macOS / Linux | `install.sh` (Bash) |
| Windows | `install.ps1` (PowerShell 5.1+) |

Both scripts are functionally equivalent and offer the same prompts and options.

The installer verifies the repository contents, then prompts you for:

1. Target environment: `Cursor` or `Claude`
2. Installation scope: `Project` or `Global`
3. Components to install: all, one component, or an interactive pick-and-choose flow

Important: the current installer overwrites existing same-name target directories and files for the components it installs. Its uninstall flow also removes the full target `skills`, `agents`, `commands`, and installed `AGENTS.md` locations for the selected environment and scope, so review the target carefully before using it in an existing setup.

### Install Examples

**macOS / Linux**

```bash
# Install everything
./install.sh

# Uninstall from a chosen environment and scope
./install.sh --uninstall
```

**Windows (PowerShell)**

```powershell
# Install everything
.\install.ps1

# Uninstall from a chosen environment and scope
.\install.ps1 -Uninstall
```

### Installation Layout

| Component | Cursor (Project) | Cursor (Global) | Claude (Project) | Claude (Global) |
| --------- | ---------------- | --------------- | ---------------- | --------------- |
| Skills | `skills/` | `~/.cursor/skills/` | `skills/` | `~/.claude/skills/` |
| Agents | `agents/` | `~/.cursor/agents/` | `agents/` | `~/.claude/agents/` |
| Commands | `.cursor/commands/` | `~/.cursor/commands/` | `.claude/commands/` | `~/.claude/commands/` |
| AGENTS.md | `.cursor/rules/AGENTS.md` | `~/.cursor/rules/AGENTS.md` | `.claude/rules/AGENTS.md` | `~/.claude/rules/AGENTS.md` |

## Manual Installation

If you want to copy assets manually instead of using the installer:

1. Clone the repository.
2. Copy only the components you need into the matching target location.
3. Use the table above to map each component to the correct project or global path.

Typical manual targets:

- Copy `skills/<skill-name>/` into `skills/`, `~/.cursor/skills/`, or `~/.claude/skills/`
- Copy `agents/*.md` into `agents/`, `~/.cursor/agents/`, or `~/.claude/agents/`
- Copy `commands/*.md` into `.cursor/commands/` or `.claude/commands/`
- Copy `rules/AGENTS.md` into `.cursor/rules/AGENTS.md`, `~/.cursor/rules/AGENTS.md`, `.claude/rules/AGENTS.md`, or `~/.claude/rules/AGENTS.md`
- Copy any needed rule files from `cursorrules/` into your own project rule structure

## Contributing

When adding or updating content in this repository:

1. Follow the structure and frontmatter conventions of neighboring files.
2. Keep instructions clear, concise, and practical.
3. Include examples or references when they improve usability.
4. Update `README.md` when the repository structure or supported assets change.
5. Update `install.sh` and `install.ps1` if a new installable top-level component is introduced.

Useful references:

- `BestPracticeToWriteCursorRuleOrMarkDown.md`
- `git-commit-guideline.md`
- `cursorrules/generate-cursorrule-guideline.md`

## Project Status

This repository is under active maintenance. Agents, skills, commands, and rule templates are updated as workflows evolve.
