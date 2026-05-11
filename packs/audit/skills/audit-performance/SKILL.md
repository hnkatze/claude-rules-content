---
name: audit-performance
description: >
  Performance audit: bundle size, rendering, lazy loading, images, memory leaks, and framework-specific optimizations.
  Trigger: Called by /audit orchestrator or standalone via /audit-performance.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "2.0"
allowed-tools: Read, Glob, Grep, Bash
---

## When to Use

- Called by `/audit` as a sub-skill
- Standalone: `/audit-performance` on a project
- User asks "check performance", "optimize", "bundle size"

---

## Checks

### Bundle & Imports (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-001 | No barrel import side effects | `import { x } from '@module'` pulling entire barrel | ⚠️ Warning |
| PERF-002 | Tree-shakeable imports | `import _ from 'lodash'` → `import debounce from 'lodash/debounce'` | ❌ Violation |
| PERF-003 | Dynamic imports for heavy libs | `import moment from 'moment'` at top level | ⚠️ Warning |
| PERF-004 | No moment.js | `import moment` → use `date-fns` or native `Intl` | ⚠️ Warning |
| PERF-005 | No lodash full bundle | `import _ from 'lodash'` or `import { x } from 'lodash'` | ❌ Violation |
| PERF-006 | No duplicate dependencies | Same utility in different packages | ⚠️ Warning |
| PERF-007 | Dev dependencies correct | Test/build tools in `dependencies` instead of `devDependencies` | ⚠️ Warning |

### Lazy Loading & Code Splitting (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-020 | Routes are lazy loaded | Eager `import` of route components | ❌ Violation |
| PERF-021 | Heavy components lazy loaded | Large components (modals, editors, charts) eagerly imported | ⚠️ Warning |
| PERF-022 | Dynamic import for conditional features | Features behind feature flags imported eagerly | 💡 Suggestion |

#### Angular-Specific
| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-030 | `loadComponent` / `loadChildren` in routes | Routes using direct component reference | ❌ Violation |
| PERF-031 | `@defer` for below-fold content | Heavy components without `@defer` | 💡 Suggestion |
| PERF-032 | `@defer (on viewport)` for lists | Large lists without viewport-based defer | 💡 Suggestion |

#### Next.js-Specific
| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-035 | `next/dynamic` for client components | Heavy client components imported directly | ⚠️ Warning |
| PERF-036 | Server Components by default | `'use client'` on components that don't need it | ⚠️ Warning |
| PERF-037 | `loading.tsx` present for routes | Route folders without `loading.tsx` | 💡 Suggestion |

#### Astro-Specific
| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-040 | Islands with correct hydration | `client:load` on non-critical components | ⚠️ Warning |
| PERF-041 | Prefer `client:visible` | Interactive components below fold using `client:load` | 💡 Suggestion |
| PERF-042 | No unnecessary `client:load` | Static components with client directive | ❌ Violation |

### Images (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-050 | Framework image component used | Raw `<img>` tags | ❌ Violation |
| PERF-051 | Images have dimensions | `<img>` / `Image` without `width`/`height` or `fill` | ❌ Violation |
| PERF-052 | Lazy loading on below-fold images | Images without `loading="lazy"` (non-hero) | ⚠️ Warning |
| PERF-053 | Priority on hero images | Above-fold images without `priority` | 💡 Suggestion |
| PERF-054 | Modern formats | `.png`, `.jpg` in public/ (prefer `.webp`, `.avif`) | 💡 Suggestion |
| PERF-055 | No oversized images | Image files > 500KB in assets | ⚠️ Warning |
| PERF-056 | SVG optimized | SVG files without optimization (check viewBox, remove metadata) | 💡 Suggestion |

#### Image Components per Framework
| Framework | Required Component | Import |
|-----------|-------------------|--------|
| Angular | `NgOptimizedImage` | `@angular/common` |
| Next.js | `next/image` | `next/image` |
| Astro | `<Image />` | `astro:assets` |

### Rendering & Reactivity (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-070 | No function calls in templates | `{{ getValue() }}` in Angular templates (recalculates every CD) | ❌ Violation |
| PERF-071 | Use `computed()` for derived state | Derived values not using `computed()` | ⚠️ Warning |
| PERF-072 | `track` in `@for` loops | `@for` without `track` expression | ❌ Violation |
| PERF-073 | OnPush change detection | Angular components without `OnPush` | ❌ Violation |
| PERF-074 | No unnecessary `subscribe()` | Manual subscribe when `async` pipe or `toSignal` works | ⚠️ Warning |
| PERF-075 | `useMemo`/`useCallback` for expensive ops | React components recalculating on every render | 💡 Suggestion |
| PERF-076 | No inline object/array literals in templates | `[style]="{}" ` or `[items]="[1,2,3]"` (new ref every render) | ⚠️ Warning |

### Memory Leaks (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-090 | Subscriptions cleaned up | `.subscribe()` without `.unsubscribe()` or `takeUntilDestroyed()` | ❌ Violation |
| PERF-091 | Event listeners cleaned up | `addEventListener` without `removeEventListener` | ❌ Violation |
| PERF-092 | Intervals/timeouts cleared | `setInterval`/`setTimeout` without clear in cleanup | ❌ Violation |
| PERF-093 | `DestroyRef` or `takeUntilDestroyed` | Angular subscriptions without modern cleanup pattern | ⚠️ Warning |
| PERF-094 | No `useEffect` without cleanup | React effects with listeners/timers missing cleanup return | ❌ Violation |

### Network & Data (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-100 | No duplicate API calls | Same endpoint called in multiple components without cache | ⚠️ Warning |
| PERF-101 | Pagination on lists | Loading all records without pagination/virtual scroll | ⚠️ Warning |
| PERF-102 | Debounce on search inputs | Search/filter inputs triggering on every keystroke | ⚠️ Warning |
| PERF-103 | Cache strategy | Frequent fetches without caching (SWR, TanStack Query, etc.) | 💡 Suggestion |
| PERF-104 | No `async/await` in loops | `for` loop with `await` inside (use `Promise.all`) | ⚠️ Warning |

### Fonts & Assets (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| PERF-110 | Font preload | Custom fonts without `preload` | 💡 Suggestion |
| PERF-111 | Font display swap | `@font-face` without `font-display: swap` | ⚠️ Warning |
| PERF-112 | No Google Fonts via CSS import | `@import url('fonts.googleapis.com')` | ⚠️ Warning |
| PERF-113 | Self-hosted fonts preferred | External font CDN in production | 💡 Suggestion |
| PERF-114 | WOFF2 format | Font files not in `.woff2` format | 💡 Suggestion |

---

## Procedure

### Step 1: Detect Framework & Dependencies

Read `package.json` and framework config to determine:
- Framework (Angular/Next.js/Astro)
- Heavy dependencies (lodash, moment, etc.)
- Image handling setup
- Build configuration

### Step 2: Scan by Category

Run checks in parallel groups:
1. **Imports & Bundle** — scan all `.ts`/`.tsx` imports
2. **Routes & Lazy Loading** — check route config files
3. **Images** — scan templates for `<img>` usage
4. **Rendering** — scan templates for function calls, missing track
5. **Memory** — scan for subscriptions, listeners, timers
6. **Network** — scan services for API patterns

### Step 3: Return Findings

```
- [ ] ❌ **PERF-002** `src/utils/helpers.ts:3` — `import _ from 'lodash'` → import specific function.
- [ ] ❌ **PERF-050** `src/components/Hero.html:8` — Raw `<img>` tag → use `NgOptimizedImage`.
- [ ] ⚠️ **PERF-074** `src/features/users/user-list.ts:25` — Manual `.subscribe()` → use `toSignal()`.
- [ ] 💡 **PERF-031** `src/features/dashboard/dashboard.html:45` — Heavy chart component → consider `@defer`.
```

---

## Notes

- **Framework-specific checks**: Only run Angular checks in Angular projects, etc.
- **Don't flag test files**: `.spec.ts`, `.test.ts` have different performance needs
- **Bundle analysis**: If `stats.json` or webpack bundle analyzer output exists, reference it
- **Context matters**: A `client:load` on a header search is fine; on a footer widget it's not
- **Images in `public/`**: Check file sizes, suggest optimization
- **Subscriptions**: In Angular, `async` pipe auto-unsubscribes, signals via `toSignal` auto-cleanup — only flag manual `.subscribe()`
