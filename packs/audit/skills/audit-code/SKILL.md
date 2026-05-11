---
name: audit-code
description: >
  Grouped code quality audit: TypeScript strictness (satisfies, as const, branded types),
  error handling, patterns, imports, architecture, and framework-specific code rules.
  Combines audit-typescript + error handling + framework patterns into one cohesive report.
  Trigger: Called by /audit orchestrator or standalone via /audit-code.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "3.0"
allowed-tools: Read, Glob, Grep, Bash, Agent
---

## When to Use

- Standalone: `/audit-code` on a project
- User asks "check my code", "review TypeScript", "patterns ok?", "code quality?"
- Called by `/audit` as the code group

---

## What This Covers

This is a **grouped audit** that combines all code quality concerns:

| Area | Check IDs | Source |
|------|-----------|-------|
| Type safety | TS-001 → TS-012 | audit-typescript |
| Type design | TS-020 → TS-031 | audit-typescript |
| Naming conventions | TS-040 → TS-048 | audit-typescript |
| Imports & exports | TS-060 → TS-067 | audit-typescript |
| Functions | TS-080 → TS-087 | audit-typescript |
| Error handling | TS-100 → TS-104 | audit-typescript |
| tsconfig strictness | TS-120 → TS-124 | audit-typescript |
| Code organization | CODE-001 → CODE-012 | this skill |
| Framework patterns | CODE-020 → CODE-040 | this skill |
| Debug & cleanup | CODE-050 → CODE-058 | this skill |
| Security basics | CODE-060 → CODE-068 | this skill |

---

## Additional Checks (CODE-*)

### Code Organization (CODE-001 → CODE-012)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| CODE-001 | File length ≤ 200 lines | Component/service files exceeding ~200 lines | ⚠️ Warning |
| CODE-002 | One component per file | Multiple components/classes exported from single file | ❌ Violation |
| CODE-003 | Colocation | Component's related files not in same folder | 💡 Suggestion |
| CODE-004 | Feature isolation | Feature importing directly from another feature | ⚠️ Warning |
| CODE-005 | Barrel exports | Feature folders without `index.ts` for clean imports | 💡 Suggestion |
| CODE-006 | No circular dependencies | Import cycles between modules | ❌ Violation |
| CODE-007 | Dead code | Exported functions/types not imported anywhere | ⚠️ Warning |
| CODE-008 | Consistent file naming | Mix of naming patterns in same directory | ⚠️ Warning |
| CODE-009 | No god files | Single file handling too many concerns (3+ unrelated) | ⚠️ Warning |
| CODE-010 | Service single responsibility | Service with methods spanning different domains | ⚠️ Warning |
| CODE-011 | Model files separate | Interfaces/types mixed into component files | 💡 Suggestion |
| CODE-012 | Constants extracted | Magic strings/numbers repeated across files | ⚠️ Warning |

### Framework Patterns (CODE-020 → CODE-040)

#### Angular-Specific

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| CODE-020 | `input()` / `output()` functions | `@Input()` / `@Output()` decorators | ❌ Violation |
| CODE-021 | `inject()` function | Constructor injection | ❌ Violation |
| CODE-022 | Signals for state | `BehaviorSubject` or mutable properties for component state | ⚠️ Warning |
| CODE-023 | `@if` / `@for` / `@switch` | `*ngIf` / `*ngFor` / `*ngSwitch` directives | ❌ Violation |
| CODE-024 | `OnPush` change detection | Missing `ChangeDetectionStrategy.OnPush` | ❌ Violation |
| CODE-025 | `[class.x]` / `[style.x]` bindings | `[ngClass]` / `[ngStyle]` directives | ⚠️ Warning |
| CODE-026 | `host` object | `@HostBinding` / `@HostListener` decorators | ⚠️ Warning |
| CODE-027 | No `standalone: true` | Explicit `standalone: true` (default since v19) | 💡 Suggestion |
| CODE-028 | Lazy loaded routes | Direct component import instead of `loadComponent` | ❌ Violation |
| CODE-029 | Functional guards | Class-based guards instead of functional `canActivate` | ⚠️ Warning |
| CODE-030 | File naming (Angular) | `.component.ts` / `.service.ts` suffixes | ⚠️ Warning |
| CODE-031 | `takeUntilDestroyed()` | Manual unsubscribe patterns | ⚠️ Warning |
| CODE-032 | `toSignal()` / `toObservable()` | Manual bridge between signals and observables | 💡 Suggestion |

#### Next.js-Specific

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| CODE-033 | Server Components by default | Unnecessary `'use client'` directive | ⚠️ Warning |
| CODE-034 | `next/image` for images | Raw `<img>` tags | ❌ Violation |
| CODE-035 | Metadata export for SEO | Pages without `metadata` or `generateMetadata` | ⚠️ Warning |
| CODE-036 | `loading.tsx` for routes | Route folders without loading UI | 💡 Suggestion |
| CODE-037 | `error.tsx` for routes | Route folders without error boundary | 💡 Suggestion |
| CODE-038 | Server Actions in separate files | Server actions inline in components | 💡 Suggestion |

#### Astro-Specific

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| CODE-039 | Content collections typed | Collections without schema in `config.ts` | ⚠️ Warning |
| CODE-040 | Islands hydration strategy | `client:load` on non-critical interactive components | ⚠️ Warning |

### Debug & Cleanup (CODE-050 → CODE-058)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| CODE-050 | No `console.log` | `console.log(` in production code | ❌ Violation |
| CODE-051 | No `console.debug` | `console.debug(` in production code | ❌ Violation |
| CODE-052 | No `debugger` | `debugger` statement | ❌ Violation |
| CODE-053 | No `TODO` without ticket | `// TODO` without issue reference | 💡 Suggestion |
| CODE-054 | No commented-out code | Blocks of commented code (3+ lines) | ⚠️ Warning |
| CODE-055 | No `alert()` / `confirm()` / `prompt()` | Browser dialog calls in production | ❌ Violation |
| CODE-056 | No hardcoded URLs | `http://localhost`, `https://api.example.com` | ⚠️ Warning |
| CODE-057 | No hardcoded credentials | API keys, passwords, tokens in source | ❌ Violation |
| CODE-058 | No `eslint-disable` without reason | `eslint-disable` without explanation comment | ⚠️ Warning |

### Security Basics (CODE-060 → CODE-068)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| CODE-060 | No `innerHTML` / `dangerouslySetInnerHTML` | Direct HTML injection without sanitization | ❌ Violation |
| CODE-061 | No `eval()` | `eval(` in source code | ❌ Violation |
| CODE-062 | No `new Function()` | Dynamic function construction | ❌ Violation |
| CODE-063 | Sanitize user input | User input passed directly to queries/commands | ❌ Violation |
| CODE-064 | CORS configured | API routes without CORS headers | ⚠️ Warning |
| CODE-065 | No secrets in code | `.env` values hardcoded, API keys in source | ❌ Violation |
| CODE-066 | Auth checks on protected routes | Route handlers without authentication check | ⚠️ Warning |
| CODE-067 | No `document.write()` | `document.write(` in source | ❌ Violation |
| CODE-068 | CSP compatible | Inline scripts/styles that would break CSP | 💡 Suggestion |

---

## Procedure

### Step 1: Detect Project & Scope

1. Determine framework (Angular/Next.js/Astro)
2. Find all source files (exclude tests, generated, node_modules)
3. Read `package.json` for dependencies
4. Read `tsconfig.json` for strictness settings
5. Check for linting config (ESLint)

### Step 2: Run Checks in Parallel

Launch 3 agents:

**Agent 1 — TypeScript Quality** (TS-001 → TS-124):
- Full audit-typescript skill
- Type safety, design, naming, imports, functions, error handling
- tsconfig strictness

**Agent 2 — Code Organization** (CODE-001 → CODE-012):
- File sizes, structure, isolation
- Dead code, circular deps
- Naming consistency

**Agent 3 — Framework + Debug + Security** (CODE-020 → CODE-068):
- Framework-specific patterns (only for detected framework)
- Debug artifacts (console.log, debugger, TODOs)
- Security basics

### Step 3: Dependency Analysis

Quick check of `package.json`:
- Deprecated packages
- Major version mismatches
- Dev deps in wrong section
- Missing peer deps warnings

### Step 4: Generate Grouped Report

---

## Output Format

```markdown
# 🧑‍💻 Code Quality Audit — {Project Name}

**Framework**: {detected}
**TypeScript**: strict: {yes/no} | isolatedModules: {yes/no} | noUncheckedIndexedAccess: {yes/no}
**Files scanned**: {N} source files
**Date**: {YYYY-MM-DD}

---

## Summary

| Area | ❌ | ⚠️ | 💡 | Status |
|------|---|---|---|--------|
| Type Safety | {n} | {n} | {n} | ✅/⚠️/❌ |
| Type Design | {n} | {n} | {n} | ✅/⚠️/❌ |
| Naming & Conventions | {n} | {n} | {n} | ✅/⚠️/❌ |
| Imports & Exports | {n} | {n} | {n} | ✅/⚠️/❌ |
| Code Organization | {n} | {n} | {n} | ✅/⚠️/❌ |
| {Framework} Patterns | {n} | {n} | {n} | ✅/⚠️/❌ |
| Error Handling | {n} | {n} | {n} | ✅/⚠️/❌ |
| Debug & Cleanup | {n} | {n} | {n} | ✅/⚠️/❌ |
| Security | {n} | {n} | {n} | ✅/⚠️/❌ |
| tsconfig | {n} | {n} | {n} | ✅/⚠️/❌ |
| **Total** | **{n}** | **{n}** | **{n}** | |

---

## Type Safety
- [ ] ❌ **TS-001** `src/services/api.ts:42` — `: any` → use `ApiResponse<User[]>`
- [ ] 💡 **TS-012** `src/lib/config.ts:5` — use `satisfies Config` for type validation with narrowing

---

## Type Design
- [ ] ⚠️ **TS-025** `src/models/status.ts:3` — `enum Status` → `type Status = 'active' | 'inactive'`
- [ ] 💡 **TS-029** `src/services/user.ts:3` — `userId: string` → branded type `UserId`

---

(... other sections ...)

## Quick Fixes

> Run `/autofix --category code` to auto-fix safe violations.

1. ❌ Remove `console.log` ({count})
2. ❌ Convert `@Input()` → `input()` ({count})
3. ⚠️ Convert `import` → `import type` ({count})
4. ⚠️ Remove `interface I` prefix ({count})
5. 💡 Add `satisfies` to config objects ({count})
```

---

## Notes

- **Framework checks are exclusive**: Only run Angular checks in Angular, Next.js in Next.js, etc.
- **Test files exempt**: `.spec.ts`, `.test.ts` have different rules (console.log ok)
- **Generated code exempt**: Swagger codegen, GraphQL types, etc.
- **Security checks are basic**: Not a replacement for a proper security audit
- **Dead code**: Only flag exports not used anywhere. Unused locals are ESLint's job
- **File length**: ~200 is soft cap. 250 ok for complex components. 300+ too long
- **Console.error/warn are allowed**: Only `console.log` and `console.debug` are violations
