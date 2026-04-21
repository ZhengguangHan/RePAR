# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repository Is

RePAR (Research → Plan → Action → Review) is a toolkit and installer for AI-assisted development with Cursor IDE and Claude Code. It contains agent definitions, reusable skills, slash commands, cursor rules, and markdown templates. It is **not a compilable project** — there are no build, test, or lint commands.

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
| AGENTS.md | `.cursor/rules/AGENTS.md` | `~/.cursor/rules/AGENTS.md` | `.claude/rules/AGENTS.md` | `~/.claude/rules/AGENTS.md` |

## Repository Architecture

### `agents/`
Agent role definitions (Markdown with YAML frontmatter). Each agent targets a specific role (planner, architect, tdd, code-reviewer, qa-engineer, e2e-runner, refactor, doc-updater, product-manager). The `rules/AGENTS.md` defines the orchestration logic — which agents to invoke and in what order for different workflows (new feature, bug fix, refactoring, pre-release).

### `skills/`
Skill packages that extend agent capabilities. Each skill is a folder with a `SKILL.md` entry point plus supporting reference docs. Key skills:
- `spec-driven-development/` — ATDD/BDD workflow with Gherkin templates
- `test-driven-development/` — TDD walking skeleton methodology
- `dotnet-coding-standards/` — .NET/C# patterns and examples
- `agent-browser/` — Browser automation for E2E testing

### `commands/`
Slash command definitions (Markdown). Each file defines a Claude/Cursor command. Notable commands:
- `init.md` — Project context discovery workflow
- `plan.md` — Creates implementation plans saved to `docs/plans/YYYY-MM-DD-{kebab-case-summary}.md`
- `repar.md` — Full spec-driven workflow: Research → Design → Implement → Verify
- `action.md` — Executes a saved plan step by step

### `cursorrules/`
Technology-specific Cursor rule files:
- `dotnet/.cursor/rules/` — 11 `.mdc` rule files for .NET/C# (API design, testing, security, performance, etc.)
- `frontend/.cursorrules` — TypeScript/Vue.js best practices

### `rules/AGENTS.md`
The installable agent orchestration guide. This is what gets copied into target projects. `AGENTS-example.md` is a real-world reference for a .NET/Vue.js project.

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
3. Update `install.sh` if the new component needs installer support
4. Use `skill-creator` skill or `cursorrules/generate-cursorrule-guideline.md` for guidance on format
