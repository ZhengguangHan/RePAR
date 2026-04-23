# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repository Is

RePAR (Research → Plan → Action → Review) is a toolkit and installer for AI-assisted development with Cursor IDE and Claude Code. It contains agent definitions, reusable skills, slash commands, and cursor rules. It is **not a compilable project** — there are no build, test, or lint commands.

## Installation

The primary interface is the interactive installer:

```bash
./install.sh           # Interactive install (prompts for environment + scope)
./install.sh --uninstall
```

The installer places components into:

| Component | Cursor (Project) | Cursor (Global) | Claude (Project) | Claude (Global) |
|-----------|-----------------|-----------------|------------------|-----------------|
| Skills | `skills/` | `~/.cursor/skills/` | `skills/` | `~/.claude/skills/` |
| Agents | `agents/` | `~/.cursor/agents/` | `agents/` | `~/.claude/agents/` |
| Commands | `.cursor/commands/` | `~/.cursor/commands/` | `.claude/commands/` | `~/.claude/commands/` |

After install, run `/project-context` in the target project to generate its `CLAUDE.md`.

## Repository Architecture

### `agents/`
Agent role definitions (Markdown with YAML frontmatter). Three roles:
- `planner` — Implementation planning for complex features
- `tdd` — Test-driven development (write tests first)
- `code-reviewer` — Review after writing or modifying code

### `skills/`
Skill packages that extend agent capabilities. Each skill is a folder with a `SKILL.md` entry point plus supporting reference docs:
- `research/` — Read-only codebase audit and unknown identification
- `plan/` — Implementation planning workflow
- `action/` — Plan execution step by step
- `spec-driven-development/` — Outside-in workflow: research → plan/spec → Gherkin + TDD → review
- `test-driven-development/` — TDD Red-Green-Refactor methodology

### `commands/`
Slash command definitions (Markdown). Each file defines a Claude/Cursor command:
- `project-context.md` — Generate the target project's CLAUDE.md
- `research.md` — Codebase research and discovery
- `plan.md` — Creates implementation plans at `docs/plans/YYYY-MM-DD-{kebab-case-summary}.md`
- `action.md` — Executes a saved plan step by step
- `repar.md` — Full spec-driven workflow: Research → Plan → Action → Review
- `code-review.md` — Review pending changes
- `coverage-check.md` — Test coverage check
- `run-all-tests-and-fix.md` — Run tests and fix failures

### `cursorrules/`
Technology-specific Cursor rule files (used only for Cursor installs):
- `dotnet/.cursor/rules/` — `.mdc` rule files for .NET/C#
- `frontend/.cursorrules` — TypeScript/Vue.js best practices

## Key Conventions

### Git Commit Format
```
<type>[optional scope]: <emoji> <description>
```

Common types: `feat` 🎉, `fix` 🔨, `docs` 🗒️, `refactor` 🚀, `test` 🧪, `clean` ♻️

### Plan Files
Implementation plans are saved to `docs/plans/YYYY-MM-DD-{kebab-case-summary}.md`.

### Writing Rules and Markdown
Follow `BestPracticeToWriteCursorRuleOrMarkDown.md` when authoring new rules or skill files. Keep rules clear, concise, and include examples.

## Contributing New Content

When adding a new agent, skill, or command:
1. Follow the existing file structure and frontmatter conventions of siblings in the same directory
2. Update `README.md` if adding a new top-level component
3. Update both `install.sh` and `install.ps1` if the new component needs installer support
