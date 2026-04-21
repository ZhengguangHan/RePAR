# AGENTS.md - Agent Orchestration Guide

This document defines how to use and orchestrate the available AI agents.

---

## Available Agents

Located in `agents/`:

| Agent | Purpose | When to Use |
|-------|---------|-------------|
| **planner** | Implementation planning | Complex features, refactoring, multi-file changes |
| **architect** | System design & architecture | Architectural decisions, new integrations, scalability |
| **tdd** | Test-driven development | New features, bug fixes — write tests FIRST |
| **code-reviewer** | Code review | After writing or modifying ANY code |
| **qa-engineer** | Test strategy & quality assurance | Writing tests, reviewing test coverage, test plans |
| **e2e-runner** | E2E testing | Critical user flows, browser automation |
| **refactor** | Dead code cleanup | Removing unused code, duplicates, dependency cleanup |
| **doc-updater** | Documentation & codemaps | After major features, architecture changes, releases |
| **product-manager** | Product requirements | Defining user stories, PRDs, business alignment |

---

## Immediate Agent Usage

Agents should be invoked **proactively** — no explicit user request needed:

| Trigger | Agent | Action |
|---------|-------|--------|
| Complex feature request | **planner** | Create implementation plan before coding |
| Architectural decision needed | **architect** | Evaluate trade-offs, propose design |
| New feature or bug fix | **tdd** | Write failing test FIRST, then implement |
| Code just written or modified | **code-reviewer** | Review for quality, security, performance |
| E2E test needed | **e2e-runner** | Write feature tests + browser automation steps |
| Code maintenance requested | **refactor** | Analyze and remove dead code safely |
| Documentation outdated | **doc-updater** | Regenerate codemaps, update docs |

---

## Common Workflows

### 1. New Feature Development

```
planner → architect (if needed) → tdd → code-reviewer → e2e-runner → doc-updater
```

1. **planner**: Break down feature into implementation steps
2. **architect**: Evaluate design if it touches architecture (new service, new database, new integration)
3. **tdd**: Write failing tests → implement → refactor (Red-Green-Refactor)
4. **code-reviewer**: Review all code changes for quality and security
5. **e2e-runner**: Add E2E tests for critical user flows
6. **doc-updater**: Update codemaps and documentation

### 2. Bug Fix

```
tdd → code-reviewer
```

1. **tdd**: Write a test that reproduces the bug (MUST fail), then fix
2. **code-reviewer**: Review the fix for regressions

### 3. Refactoring

```
planner → refactor → code-reviewer → tdd (verify coverage)
```

1. **planner**: Plan the refactoring scope and steps
2. **refactor**: Identify and remove dead code, consolidate duplicates
3. **code-reviewer**: Review changes for correctness
4. **tdd**: Verify 80%+ coverage is maintained

### 4. Architecture Change

```
architect → planner → tdd → code-reviewer → doc-updater
```

1. **architect**: Evaluate trade-offs, create ADR
2. **planner**: Break down implementation steps
3. **tdd**: Test-first implementation
4. **code-reviewer**: Review all changes
5. **doc-updater**: Update architecture docs and codemaps

### 5. Pre-Release Audit

```
code-reviewer + refactor + e2e-runner + doc-updater (parallel)
```

1. **code-reviewer**: Full codebase review
2. **refactor**: Clean up dead code and unused dependencies
3. **e2e-runner**: Run all E2E tests, verify critical flows pass
4. **doc-updater**: Comprehensive documentation audit

---

## Parallel Task Execution

ALWAYS use parallel execution for independent operations:

```markdown
# GOOD: Parallel execution
Launch agents in parallel:
1. Agent 1: code-reviewer — Review backend changes
2. Agent 2: e2e-runner — Run E2E tests for affected features
3. Agent 3: doc-updater — Update codemaps for changed modules

# BAD: Sequential when unnecessary
First code-reviewer, then e2e-runner, then doc-updater
```

### Parallel Combinations

| Scenario | Parallel Agents |
|----------|----------------|
| After feature complete | code-reviewer + e2e-runner + doc-updater |
| Pre-release | code-reviewer + refactor + e2e-runner |
| After refactoring | code-reviewer + tdd (coverage check) |
| Documentation sprint | doc-updater (backend) + doc-updater (frontend) |

---

## Multi-Perspective Analysis

For complex problems, use split-role sub-agents:

| Role | Focus Area |
|------|-----------|
| **architect** | System design, scalability, data flow |
| **code-reviewer** | Code quality, security, performance |
| **tdd** | Test coverage, edge cases, regression risk |
| **qa-engineer** | Test strategy, user journey coverage |
| **product-manager** | Requirements clarity, business alignment |

Example — Evaluating a new feature:
1. **product-manager**: Define requirements and acceptance criteria
2. **architect**: Assess technical feasibility and design
3. **planner**: Create implementation plan
4. **tdd**: Define test strategy and edge cases

---

## Agent Invocation Rules

### Always Invoke (Mandatory)

- **code-reviewer** — After ANY code change, before commit
- **tdd** — For ANY new feature or bug fix (test-first)

### Invoke When Applicable

- **planner** — When task involves 3+ files or has dependencies
- **architect** — When adding new services, databases, integrations, or changing data flow
- **e2e-runner** — When modifying user-facing features or critical flows
- **refactor** — During scheduled maintenance or when code smells are detected
- **doc-updater** — After major features, architecture changes, or dependency updates
- **product-manager** — When requirements are unclear or user stories need refinement
- **qa-engineer** — When test strategy needs planning or coverage needs review

### Never Skip

1. **Tests before code** — tdd agent ensures Red-Green-Refactor
2. **Review after code** — code-reviewer catches issues before commit
3. **Build verification** — build must pass after every change
4. **Database rule** — If database modifications needed, **STOP and ask** before proceeding
5. **Plan update after each implementation batch** — Update the active file in `docs/plans/` before reporting progress or asking for feedback

---

**End of AGENTS.md**
