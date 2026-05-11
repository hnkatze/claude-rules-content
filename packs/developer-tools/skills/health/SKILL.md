---
name: health
description: >
  Project-level health check covering dependencies, security, structure, and configuration.
  Trigger: When user runs /health, asks about project health, or wants a project overview.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
allowed-tools: Read, Glob, Grep, Bash, Agent
---

## When to Use

- User runs `/health`
- User asks "how's the project?", "check dependencies", "is everything ok?"
- Before a release to verify project health
- When onboarding to a new project to understand its state

---

## Health Check Categories

### 1. Dependencies (package.json)

| Check | How | Severity |
|-------|-----|----------|
| Outdated packages | `npm outdated` | ⚠️ Warning |
| Security vulnerabilities | `npm audit` | ❌ Critical if high/critical |
| Unused dependencies | Grep imports vs package.json deps | ⚠️ Warning |
| Misplaced deps | devDependency used in src/ or dependency only in tests | ⚠️ Warning |
| Duplicate packages | `npm ls --all` check for duplicates | 💡 Info |
| Missing peer deps | `npm ls` warnings | ⚠️ Warning |

### 2. Project Configuration

| Check | What to look for | Severity |
|-------|-----------------|----------|
| TypeScript strict mode | `strict: true` in tsconfig.json | ❌ Violation if off |
| ESLint configured | .eslintrc or eslint.config exists | ⚠️ Warning if missing |
| Prettier configured | .prettierrc or prettier config exists | ⚠️ Warning if missing |
| .gitignore complete | node_modules, dist, .env, IDE files listed | ⚠️ Warning |
| Environment files | .env not tracked, .env.example exists | ❌ Critical if .env tracked |
| Editor config | .editorconfig exists | 💡 Info |

### 3. Security

| Check | How | Severity |
|-------|-----|----------|
| Secrets in code | Grep for API keys, tokens, passwords in src/ | ❌ Critical |
| .env tracked by git | `git ls-files .env` | ❌ Critical |
| Hardcoded URLs | Grep for `http://` or `https://` in src/ (should use env vars) | ⚠️ Warning |
| npm audit | `npm audit --json` | Based on severity |

Patterns to grep for secrets:
```
(api[_-]?key|apikey|secret|password|token|auth)[\s]*[=:][\s]*['"][^'"]+['"]
```

### 4. Code Health Metrics

| Check | How | Threshold |
|-------|-----|-----------|
| Large files | Find files > 200 lines in src/ | ⚠️ if > 300, 💡 if > 200 |
| Orphan files | Components/services not imported anywhere | ⚠️ Warning |
| TODO count | Grep for `// TODO` | 💡 Info (list them) |
| Empty catch blocks | Grep for `catch.*\{\s*\}` | ⚠️ Warning |
| console.log count | Grep in src/ (excluding tests) | ⚠️ Warning if > 0 |

### 5. Structure Compliance

Based on detected framework, verify folder structure matches rules:

| Framework | Rule file | Key checks |
|-----------|-----------|------------|
| Angular | `angular-structure.md` | core/, shared/, features/ separation |
| Next.js | `nextjs-structure.md` | App Router structure, special files |
| Astro | `astro-structure.md` | Pages, layouts, content collections |

### 6. Build & CI

| Check | How | Severity |
|-------|-----|----------|
| Lock file exists | package-lock.json present | ⚠️ Warning if missing |
| Lock file in sync | `npm ci` would succeed | ⚠️ Warning |
| Scripts defined | build, test, lint in package.json | 💡 Info |
| CI config exists | .github/workflows/ or similar | 💡 Info |

---

## Procedure

### Step 1: Detect Project

Read `package.json` to determine:
- Project name and version
- Framework (Angular/Next.js/Astro)
- Dependencies count
- Scripts available

### Step 2: Run Checks in Parallel

Launch parallel agents for independent categories:
- Agent 1: Dependencies (npm outdated, npm audit)
- Agent 2: Security (secrets scan, .env check)
- Agent 3: Code metrics (file sizes, orphans, TODOs)
- Agent 4: Structure compliance
- Agent 5: Configuration check

### Step 3: Generate Report

```markdown
# 🏥 Project Health Report — {Project Name}

**Framework**: {framework} | **Node**: {version} | **Date**: {date}

## Vitals

| Metric | Value | Status |
|--------|-------|--------|
| Dependencies | {total} ({outdated} outdated) | ✅/⚠️ |
| Security | {vulns} vulnerabilities | ✅/❌ |
| Code Quality | {large files} large files, {todos} TODOs | ✅/⚠️ |
| Configuration | {missing configs} | ✅/⚠️ |
| Structure | {compliance}% compliant | ✅/⚠️/❌ |

## Overall Health: {score}/100 — {emoji} {status}

## Details

### 📦 Dependencies
{findings}

### 🔒 Security
{findings}

### 📊 Code Metrics
{findings}

### 🏗️ Structure
{findings}

### ⚙️ Configuration
{findings}

## Priority Actions

1. {most critical fix}
2. {second priority}
3. ...
```

---

## Scoring

| Range | Status | Meaning |
|-------|--------|---------|
| 90-100 | ✅ Healthy | Minor improvements only |
| 70-89 | ⚠️ Needs Attention | Some issues to address |
| 50-69 | 🟠 At Risk | Significant issues |
| 0-49 | ❌ Critical | Immediate action needed |

**Scoring weights**:
- Security: 30% (critical issues = instant fail)
- Dependencies: 20%
- Code Quality: 20%
- Structure: 15%
- Configuration: 15%

---

## Important Rules

- **Never run `npm install` or `npm update`** — only report, don't modify
- **Never run build commands** — blocked by permissions
- **Secrets found = immediate alert** — don't include the actual secret in the report
- **Be actionable** — every finding should have a recommended fix
- **Compare to rules** — reference which rule file defines each standard
