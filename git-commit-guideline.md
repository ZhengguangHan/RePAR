# Git Commit Message Guidelines

## Commit Message Format

### Structure
```
<type>[optional scope]: <emoji> <description>

[optional body]

[optional footer]
```

### Rules
1. Header (first line) must not exceed 72 characters
2. Subject starts with clear, imperative verb (Add, Update, Fix, etc.)
3. Scope (in parentheses) is optional - indicates affected codebase area
4. Always Find the relative emoji based on the commit context type and put before description (like 'feat(auth): 🎉 add JWT authentication')
5. Body and Footer should maintain 72-character line limit
6. Use Body for context or reasoning behind changes


## Type Values & Emojis

| Type | Emoji | Usage |
|------|-------|-------|
| feat | 🎉 | New feature/file/component |
| fix | 🔨 | Bug fixes |
| docs | 🗒️ | Documentation changes |
| refactor | 🚀 | Code restructuring |
| test | 🧪 | Test-related changes |
| update | 🎨 | UI/styling updates |
| replace | 🔥 | Text/typo fixes |
| revert | 🤖 | Revert changes |
| clean | ♻️ | Remove redundant code |
| bad | 💩 | Fix poor-quality code |
| merge | 💡 | Code/branch merges |
| api | ⚠️ | Backend/API work |
| working | 🚧 | Work in progress |

## Examples

```
feat(auth): 🎉 add JWT authentication

Implement JWT-based authentication system for secure API access.
- Add JWT token generation
- Implement token validation
- Set up refresh token flow

Closes #123
```

```
fix(ui): 🔨 resolve mobile menu overlap

Fix mobile navigation menu overlapping with main content on small screens.
```

```
docs: 🗒️ update API documentation

Update API endpoints documentation with new authentication requirements.