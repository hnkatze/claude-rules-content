---
name: audit
description: >
  Audits project code against configured rules and development patterns.
  Orchestrates specialized sub-audits and outputs a GitHub Issue-style checklist.
  Trigger: When user runs /audit, wants to check code compliance, or asks to verify rules adherence.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "2.0"
allowed-tools: Read, Glob, Grep, Bash, Agent
---

## When to Use

- User runs `/audit`, `/audit --changed`, or `/audit --category <name>`
- User asks "are we following our rules?", "check patterns", "review compliance"
- Before a major PR to verify codebase alignment
- After onboarding new rules to check existing code

---

## Modes

| Mode | Command | What it audits |
|------|---------|----------------|
| **Full** | `/audit` | All source files in the project |
| **Changed** | `/audit --changed` | Only git-changed files (staged + unstaged + untracked) |
| **Category** | `/audit --category <name>` | Only a specific category |
| **Quick** | `/audit --quick` | Only Critical (❌) checks, skip suggestions |

**Default**: If no flag is provided, run **full** mode.

### Available Categories

#### Grouped (recommended — run these for full coverage)

| Category | Skill | Includes | Standalone |
|----------|-------|----------|------------|
| `styles` | `audit-styles` | Tailwind + Dark Mode + Responsive + Design System + Animation | `/audit-styles` |
| `html` / `markup` | `audit-html` | Semantic HTML + A11y + ARIA + Forms + Keyboard + SEO | `/audit-html` |
| `code` | `audit-code` | TypeScript + Error Handling + Framework Patterns + Security | `/audit-code` |
| `performance` / `perf` | `audit-performance` | Bundle + Lazy Loading + Images + Memory + Rendering | `/audit-performance` |

#### Individual (deep-dive into a specific area)

| Category | Skill | Standalone |
|----------|-------|------------|
| `typescript` / `ts` | `audit-typescript` | `/audit-typescript` |
| `tailwind` / `tw` | `audit-tailwind` | `/audit-tailwind` |
| `darkmode` / `dark` | `audit-darkmode` | `/audit-darkmode` |
| `accessibility` / `a11y` | `audit-a11y` | `/audit-a11y` |

#### Skill Hierarchy

```
/audit (orchestrator)
├── /audit-styles (grouped)
│   ├── audit-tailwind (TW-*)
│   ├── audit-darkmode (DM-*)
│   └── own checks (STY-*)
├── /audit-html (grouped)
│   ├── audit-a11y (A11Y-*)
│   └── own checks (HTML-*)
├── /audit-code (grouped)
│   ├── audit-typescript (TS-*)
│   └── own checks (CODE-*)
└── /audit-performance (standalone)
    └── own checks (PERF-*)
```

---

## Severity Levels

| Level | Icon | Meaning | Auto-fixable? |
|-------|------|---------|--------------|
| ❌ Critical | ❌ | Breaks a MUST/MUST NOT rule | Often yes (`/autofix`) |
| ⚠️ Warning | ⚠️ | Breaks a SHOULD/recommended pattern | Sometimes |
| 💡 Suggestion | 💡 | Best practice improvement | Manual review |

---

## Audit Procedure

### Step 1: Detect Project Type

Scan the project root:

```
angular.json         → Angular
next.config.*        → Next.js
astro.config.*       → Astro
package.json only    → Generic TypeScript/Node
```

**Only apply rules relevant to the detected framework.**

### Step 2: Determine File Scope

**Full mode**: Use Glob to find all source files:
```
Glob: src/**/*.{ts,tsx,html,astro,vue,svelte,css}
Exclude: node_modules, dist, .angular, .next, *.spec.ts, *.test.ts, *.d.ts
```

**Changed mode**: Get changed files via git:
```bash
git diff --name-only HEAD
git diff --name-only --cached
git ls-files --others --exclude-standard
```
Filter to source files only.

### Step 3: Launch Grouped Audits in Parallel

Launch **4 agents in parallel**, one per group. Each reads its skill file and orchestrates its sub-skills internally.

| Agent | Skill | What it runs |
|-------|-------|-------------|
| Agent 1 | `audit-styles` | audit-tailwind + audit-darkmode + STY-* checks |
| Agent 2 | `audit-html` | audit-a11y + HTML-* checks |
| Agent 3 | `audit-code` | audit-typescript + CODE-* checks (includes framework patterns) |
| Agent 4 | `audit-performance` | PERF-* checks |

Each agent returns findings as checklist items with IDs.

### Step 4: Collect & Deduplicate

Merge all findings from 4 agents. Remove duplicates (same file:line flagged by multiple audits).

### Step 5: Generate Issue Checklist Report

---

## Output Format: Issue Checklist

The report MUST be formatted as a **GitHub Issue-style checklist** that can be copy-pasted directly into a GitHub Issue or PR description.

```markdown
# 🔍 Audit Report — {Project Name}

**Framework**: {Angular | Next.js | Astro | Generic TS}
**Mode**: {Full | Changed | Category: X} — {N} files scanned
**Date**: {YYYY-MM-DD}

---

## Summary

| Category | ❌ | ⚠️ | 💡 | Total |
|----------|---|---|---|-------|
| TypeScript | {n} | {n} | {n} | {n} |
| Tailwind | {n} | {n} | {n} | {n} |
| Dark Mode | {n} | {n} | {n} | {n} |
| Performance | {n} | {n} | {n} | {n} |
| Accessibility | {n} | {n} | {n} | {n} |
| {Framework} | {n} | {n} | {n} | {n} |
| **Total** | **{n}** | **{n}** | **{n}** | **{n}** |

**Verdict**: ✅ Clean / ⚠️ Needs Attention / ❌ Action Required

---

## TypeScript

### Critical ❌
- [ ] **TS-001** `src/services/api.ts:42` — `: any` on `response`. Use `ApiResponse<User[]>` interface.
- [ ] **TS-008** `src/utils/helpers.ts:15` — `: Function` type. Use `(args: string[]) => void`.

### Warnings ⚠️
- [ ] **TS-025** `src/models/status.ts:3` — `enum OrderStatus` → use `type OrderStatus = 'pending' | 'completed'`
- [ ] **TS-060** `src/features/users/user-list.ts:1` — `import { User }` is type-only → `import type { User }`

### Suggestions 💡
- [ ] **TS-024** `src/lib/config.ts:8` — Config object → add `as const` for literal types

---

## Tailwind

### Critical ❌
- [ ] **TW-007** `src/styles/components.css:12` — CSS layout rules found. Move to Tailwind utilities.
- [ ] **TW-021** `src/components/Card.tsx:5` — `bg-white` without `dark:` pair → add `dark:bg-gray-950`

### Warnings ⚠️
- [ ] **TW-061** `src/components/Badge.tsx:8` — `bg-[#22c55e]` → use `bg-green-500`
- [ ] **TW-043** `src/components/Grid.tsx:3` — `grid-cols-3` without responsive → add `md:grid-cols-3` with `grid-cols-1` base

### Suggestions 💡
- [ ] **TW-081** `src/components/Modal.tsx:15` — `transition-all` → `transition-opacity` (more performant)

---

## Dark Mode

### Critical ❌
- [ ] **DM-020** `src/components/Header.tsx:4` — `bg-white` missing dark pair → `dark:bg-gray-950`
- [ ] **DM-021** `src/components/Header.tsx:6` — `text-gray-900` missing dark pair → `dark:text-gray-100`

### Warnings ⚠️
- [ ] **DM-043** `src/assets/logo.svg` — Hardcoded `fill="#1a1a1a"` → use `currentColor`

---

## Performance

### Critical ❌
- [ ] **PERF-005** `src/utils/helpers.ts:1` — `import _ from 'lodash'` → `import debounce from 'lodash/debounce'`
- [ ] **PERF-050** `src/components/Hero.html:8` — Raw `<img>` → use `NgOptimizedImage`

### Warnings ⚠️
- [ ] **PERF-074** `src/features/users/user-list.ts:25` — `.subscribe()` → use `toSignal()` or `async` pipe

### Suggestions 💡
- [ ] **PERF-031** `src/features/dashboard/dashboard.html:45` — Heavy chart → consider `@defer (on viewport)`

---

## Accessibility

### Critical ❌
- [ ] **A11Y-001** `src/components/Card.tsx:15` — `<div onClick={...}>` → use `<button>`
- [ ] **A11Y-040** `src/components/LoginForm.tsx:22` — `<input type="email">` missing label

### Warnings ⚠️
- [ ] **A11Y-064** `src/components/Accordion.tsx:8` — Missing `aria-expanded` on toggle
- [ ] **A11Y-081** `src/components/Button.css:3` — `outline: none` without `:focus-visible` replacement

### Suggestions 💡
- [ ] **A11Y-068** `src/layouts/MainLayout.tsx` — No skip navigation link

---

## {Framework-Specific}

### Critical ❌
- [ ] ...

### Warnings ⚠️
- [ ] ...

---

## Quick Fix Guide

> Run `/autofix` to automatically fix all **safe** violations (marked with 🔧).
> Run `/autofix --category typescript` to fix only TypeScript violations.

### Top Priority (fix these first)
1. ❌ Remove all `: any` types ({count} occurrences)
2. ❌ Add dark mode pairs to color utilities ({count} missing)
3. ❌ Replace raw `<img>` with framework image component ({count} files)
4. ❌ Add labels to form inputs ({count} missing)

### Quick Wins (easy to fix)
1. ⚠️ Convert `import` to `import type` ({count} imports)
2. ⚠️ Replace arbitrary colors with Tailwind tokens ({count} values)
3. ⚠️ Add `aria-expanded` to toggleable elements ({count} elements)
```

---

## Rules for the Report

1. **Every finding is a checkbox** (`- [ ]`) — users can check them off as they fix
2. **Every finding has an ID** — enables cross-reference with `/autofix`
3. **Every finding has file:line** — enables direct navigation
4. **Every finding has a fix suggestion** — don't just state the problem
5. **Group by category, then by severity** — ❌ first, then ⚠️, then 💡
6. **Summary table at top** — quick overview of the state
7. **Quick Fix Guide at bottom** — actionable next steps
8. **No empty sections** — if a category is clean, show `✅ All checks passed` instead of empty list

### Clean Category Example

```markdown
## TypeScript

✅ **All {N} checks passed** — no violations found.
```

---

## Important Notes

- **Don't be overly strict**: Context matters. A `console.log` in a CLI tool is fine.
- **Skip test files**: `.spec.ts`, `.test.ts`, `.test.tsx` have looser rules
- **Skip generated files**: Swagger codegen, GraphQL types, etc.
- **Be constructive**: Always show the fix, not just the problem
- **Parallelize**: Launch sub-audit agents concurrently for speed
- **Deduplicate**: Same file:line flagged by multiple audits → show once
- **Quick mode** (`--quick`): Only show ❌ Critical violations, skip ⚠️ and 💡
- **Category mode**: Only run and report the requested category
