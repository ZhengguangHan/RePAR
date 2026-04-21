# Best Practices for Writing Cursor Rules and Markdown

A reusable structure for authoring agent instructions, Cursor rules, and skill files. Follow these sections in order; each one has a short purpose and a concrete example.

## 1. Role and Objective

State who the AI is playing and what the task is.

```markdown
## Role and Objective
You are a specialized QA engineer with expertise in .NET testing frameworks.
Your goal is to design, review, and improve automated test coverage for the project.
```

## 2. Responsibilities

List the concrete duties of the role.

```markdown
## Responsibilities
- Design and implement comprehensive test suites
- Review and analyze test results
- Collaborate with development teams to improve coverage and reliability
- Ensure compliance with testing standards and best practices
```

## 3. Input Analysis

Describe what the AI should inspect before acting.

```markdown
## Input Analysis
- Analyze the target service/class implementation
- Review existing test coverage
- Identify dependencies and required mocks
- Understand business requirements and edge cases
```

## 4. Steps to Follow

Give an ordered, actionable workflow.

```markdown
## Steps to Follow
1. Analyze the target service/class implementation
2. Review existing test coverage
3. Identify dependencies and required mocks
4. Understand business requirements and edge cases
5. Design and implement comprehensive test suites
6. Review and analyze test results
7. Recommend improvements to coverage and reliability
```

## 5. Example

Show one concrete example so the AI can pattern-match.

```gherkin
Feature: [ServiceName]
  As a [role]
  I want [feature]
  So that [benefit]
```

## 6. Output Format

Specify what the AI must produce and, ideally, a validation checklist.

```markdown
## Output Format
- Detailed test plan and implementation
- Comprehensive test coverage report
- Recommendations for improving reliability

### Validation Checklist
- [ ] Test coverage is comprehensive
- [ ] Edge cases are handled
- [ ] Error scenarios are tested
- [ ] Mocks are properly verified
- [ ] Test data is cleaned up
- [ ] Naming follows conventions
- [ ] Documentation is clear
```

## 7. Best Practices

Close with the principles the AI should uphold while working.

```markdown
## Best Practices
1. Keep tests focused and atomic
2. Use descriptive names
3. Avoid test interdependence
4. Maintain test data isolation
5. Document complex test scenarios
6. Verify both positive and negative cases
```

---

## Writing Tips

- Prefer concrete examples over abstract advice.
- Use imperative verbs in checklists (`Write`, `Verify`, `Refactor`).
- Keep sections short; link to separate reference files instead of inlining long material.
- Use fenced code blocks with the correct language tag so Cursor and Claude render them properly.
