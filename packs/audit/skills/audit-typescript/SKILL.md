---
name: audit-typescript
description: >
  Deep TypeScript audit: type safety, modern patterns (satisfies, as const, branded types,
  import type), naming, imports, error handling, and best practices.
  Trigger: Called by /audit orchestrator or standalone via /audit-typescript.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "3.0"
allowed-tools: Read, Glob, Grep, Bash
---

## When to Use

- Called by `/audit` as a sub-skill
- Standalone: `/audit-typescript` on a project
- User asks "check my types", "review TypeScript", "any types?"

---

## Checks

### Type Safety (Critical ❌)

| ID | Check | Pattern to Find | Severity |
|----|-------|----------------|----------|
| TS-001 | No `any` type | `: any`, `as any`, `<any>`, `: any[]` | ❌ Violation |
| TS-002 | No `@ts-ignore` | `@ts-ignore` (use `@ts-expect-error` with reason instead) | ❌ Violation |
| TS-003 | `@ts-expect-error` has explanation | `@ts-expect-error` alone without comment | ⚠️ Warning |
| TS-004 | Minimize `as` type assertions | `as Type` (prefer type guards/narrowing) | ⚠️ Warning |
| TS-005 | No non-null assertions | `variable!.` or `variable!` at end | ⚠️ Warning |
| TS-006 | No implicit `any` in callbacks | `(e) =>`, `(err) =>` without type annotation | ⚠️ Warning |
| TS-007 | Use `unknown` over `any` | `: any` where `unknown` + type guard works | ❌ Violation |
| TS-008 | No `Function` type | `: Function` (use specific signature `() => void`) | ❌ Violation |
| TS-009 | No `Object` type | `: Object` (use `Record<string, unknown>` or specific) | ❌ Violation |
| TS-010 | No `{}` as type | `: {}` (use `Record<string, unknown>` or specific) | ⚠️ Warning |
| TS-011 | No redundant type annotations | `const x: number = 0` when inference suffices | 💡 Suggestion |
| TS-012 | Use `satisfies` for validation | `as const` or type annotation when `satisfies` preserves narrowing | 💡 Suggestion |

### Type Design (Important ⚠️)

| ID | Check | What to Look For | Severity |
|----|-------|-----------------|----------|
| TS-020 | `interface` for object shapes | `type X = { ... }` that should be `interface` | ⚠️ Warning |
| TS-021 | `type` for unions/intersections | `interface` misused for union (wrong) | ⚠️ Warning |
| TS-022 | Discriminated unions for state | State types without discriminant field | 💡 Suggestion |
| TS-023 | `readonly` on immutable properties | Mutable properties that never change | 💡 Suggestion |
| TS-024 | `as const` for literal types | Static config/arrays without `as const` | 💡 Suggestion |
| TS-025 | No `enum` (prefer string unions) | `enum X {` (runtime cost, use string union) | ⚠️ Warning |
| TS-026 | Generic constraints | `<T>` without `extends` when constraint needed | 💡 Suggestion |
| TS-027 | Avoid `Partial<T>` overuse | `Partial<>` where required fields exist | ⚠️ Warning |
| TS-028 | Use `satisfies` for config objects | Config objects using `as` or redundant annotation | 💡 Suggestion |
| TS-029 | Use branded types for IDs | String/number IDs that could be mixed up | 💡 Suggestion |
| TS-030 | Use template literal types | String patterns that could be type-checked (`on${Event}`) | 💡 Suggestion |
| TS-031 | Descriptive generic names | Single-letter generics `<T>` when `<TData>` is clearer | 💡 Suggestion |

### Naming Conventions (Important ⚠️)

| ID | Check | Rule | Severity |
|----|-------|------|----------|
| TS-040 | Interfaces: PascalCase | `interface user_profile` → `UserProfile` | ❌ Violation |
| TS-041 | No `I` prefix on interfaces | `interface IUser` → `interface User` | ⚠️ Warning |
| TS-042 | Types: PascalCase | `type api_response` → `ApiResponse` | ❌ Violation |
| TS-043 | Variables: camelCase | `const user_name` → `userName` | ⚠️ Warning |
| TS-044 | Constants: UPPER_SNAKE_CASE | `const maxRetries` → `MAX_RETRIES` (module-level) | ⚠️ Warning |
| TS-045 | Booleans: is/has/can/should prefix | `const active` → `isActive` | ⚠️ Warning |
| TS-046 | Functions: camelCase | `function GetUser` → `getUser` | ⚠️ Warning |
| TS-047 | No Hungarian notation | `strName`, `arrItems`, `numCount` | ⚠️ Warning |
| TS-048 | Files: kebab-case | `UserProfile.ts` → `user-profile.ts` | ⚠️ Warning |

### Imports & Exports (Important ⚠️)

| ID | Check | Pattern | Severity |
|----|-------|---------|----------|
| TS-060 | `import type` for type-only imports | `import { User }` when only used as type | ⚠️ Warning |
| TS-061 | No circular imports | Import cycles between modules | ❌ Violation |
| TS-062 | Barrel exports exist | Feature folders without `index.ts` | 💡 Suggestion |
| TS-063 | No deep imports | `import from '../../core/services/auth/helpers/token'` | ⚠️ Warning |
| TS-064 | Grouped imports | External → Internal → Types not followed | 💡 Suggestion |
| TS-065 | No default exports (prefer named) | `export default` in non-page files | 💡 Suggestion |
| TS-066 | No side-effect imports without reason | `import './polyfills'` without comment | 💡 Suggestion |
| TS-067 | Re-export types with `export type` | `export { User }` in barrel when `User` is only a type | ⚠️ Warning |

### Functions & Methods (Important ⚠️)

| ID | Check | Rule | Severity |
|----|-------|------|----------|
| TS-080 | Explicit return types on exports | `export function foo()` without return type | ⚠️ Warning |
| TS-081 | No parameter count > 3 | Functions with 4+ params (use object param) | ⚠️ Warning |
| TS-082 | Default params over optional+fallback | `x?: string` then `x ?? 'default'` | 💡 Suggestion |
| TS-083 | async/await over .then() chains | `.then().then()` chains | ⚠️ Warning |
| TS-084 | No floating promises | `asyncFunction()` without await | ❌ Violation |
| TS-085 | Error handling in async | `async` without try/catch or .catch() | ⚠️ Warning |
| TS-086 | Pure functions preferred | Functions with side effects that could be pure | 💡 Suggestion |
| TS-087 | `readonly` params for arrays/objects | Function params mutating input arrays/objects | ⚠️ Warning |

### Error Handling (Critical ❌)

| ID | Check | Pattern | Severity |
|----|-------|---------|----------|
| TS-100 | No empty catch blocks | `catch (e) { }` or `catch { }` | ❌ Violation |
| TS-101 | No catch-and-ignore | `catch (e) { /* ignore */ }` | ❌ Violation |
| TS-102 | Typed error handling | `catch (e)` without `instanceof` check or type guard | ⚠️ Warning |
| TS-103 | Result pattern for fallible ops | Functions that throw instead of returning Result | 💡 Suggestion |
| TS-104 | No `throw` of non-Error | `throw 'message'` or `throw 42` instead of `throw new Error()` | ⚠️ Warning |

### tsconfig Strictness (Setup ⚙️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| TS-120 | `strict: true` enabled | Missing or `false` in tsconfig | ❌ Violation |
| TS-121 | `isolatedModules: true` | Missing (needed for modern bundlers) | ⚠️ Warning |
| TS-122 | `noUncheckedIndexedAccess` | Missing (catches array/object index bugs) | 💡 Suggestion |
| TS-123 | `exactOptionalPropertyTypes` | Missing (stricter optional props) | 💡 Suggestion |
| TS-124 | `skipLibCheck: true` for speed | Missing (speeds up compilation) | 💡 Suggestion |

---

## Procedure

### Step 1: Analyze tsconfig

Read `tsconfig.json` for:
- Strict mode settings
- Module system
- Target
- Custom paths

### Step 2: Find TypeScript Files

```
Glob: src/**/*.ts, src/**/*.tsx
Exclude: *.spec.ts, *.test.ts, *.d.ts, node_modules, dist
```

### Step 3: Run Checks

Use Grep tool for pattern-based checks. For each check:
1. Search for the pattern
2. Record file:line for each match
3. Classify by severity

### Step 4: Return Findings

```
- [ ] ❌ **TS-001** `src/services/api.ts:42` — `: any` on response variable. Use typed response interface.
- [ ] ⚠️ **TS-041** `src/models/user.ts:5` — `interface IUser` — drop the `I` prefix → `User`
- [ ] 💡 **TS-028** `src/lib/config.ts:10` — Config object → use `satisfies` for type validation with narrowing
- [ ] 💡 **TS-029** `src/services/user.ts:3` — `userId: string` → consider branded type `UserId`
```

---

## Scan Commands Reference

```bash
# TS-001: any types
Grep: `: any\b|as any\b|<any>|any\[\]`

# TS-002: ts-ignore
Grep: `@ts-ignore`

# TS-008: Function type
Grep: `: Function\b`

# TS-009: Object type
Grep: `: Object\b`

# TS-011: redundant annotations
Grep: `const \w+: (string|number|boolean) = `

# TS-025: enums
Grep: `\benum\s+\w+`

# TS-041: I-prefix interfaces
Grep: `interface I[A-Z]\w+`

# TS-060: missing import type
Grep: `import \{.*\} from` (then check if used only as type)

# TS-067: re-export types
Grep: `export \{` in index.ts (check if items are type-only)

# TS-084: floating promises
Grep: `^\s+\w+\(.*\)\s*;?\s*$` (async calls without await)

# TS-100: empty catch
Grep (multiline): `catch\s*\([^)]*\)\s*\{\s*\}`

# TS-104: throw non-Error
Grep: `throw ['"\d]`

# TS-120: tsconfig strict
Read tsconfig.json, check "strict": true
```

---

## Notes

- Skip `.spec.ts` and `.test.ts` files — test files have looser rules
- Skip `.d.ts` declaration files
- **TS-065** (no default exports): Don't flag in Next.js page/layout files where required
- **TS-025** (no enum): Don't flag if used for bitflags or numeric iteration
- **TS-011** (redundant annotations): Don't flag exported function return types
- **TS-029** (branded types): Only suggest for domain IDs passed across boundaries
- **TS-031** (generic names): `T` is fine for simple single-generic functions
- Context matters — when in doubt, mark as 💡 Suggestion not ❌ Violation
