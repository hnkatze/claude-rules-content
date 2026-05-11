---
name: autofix
description: >
  Automatically fixes code violations detected by audit v3.0 rules.
  Supports all audit IDs (TS-*, TW-*, PERF-*, DM-*, STY-*, A11Y-*, HTML-*, CODE-*, ANG-*, NX-*, ASTRO-*).
  Trigger: When user runs /audit:fix, /autofix, asks to fix violations, or wants to auto-correct patterns.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "3.0"
allowed-tools: Read, Edit, Glob, Grep, Bash, Agent
---

## When to Use

- User runs `/audit:fix`, `/audit:fix TS-001 DM-020`, `/autofix`, or `/autofix --category <name>`
- User says "fix the violations", "correct the patterns", "update legacy code"
- After running `/audit:scan` or `/audit:deep` and wanting to auto-fix reported issues
- User pastes specific audit IDs: "fix TS-001 and TW-021"

---

## Pre-check: Load DESIGN.md if present

**Before applying any fix, read `./DESIGN.md` at the project root.**

- If `./DESIGN.md` exists, it is the **AUTHORITATIVE source of truth** for replacement tokens.
- When resolving a fix, map arbitrary values to the **NEAREST token from DESIGN.md**, not to generic Tailwind palette.
  - Example: `bg-[#3b82f6]` → `bg-accent-primary` (DESIGN.md token) instead of `bg-blue-500` (generic Tailwind).
  - Example: `p-[16px]` → DESIGN.md §5 spacing token (e.g. `p-4` if that's the documented scale step).
  - Example: `rounded-[10px]` → nearest DESIGN.md §6 radius token (e.g. `rounded-md`).
- Applies to all categories: colors (TW-061, DM-*), spacing (STY-020), radius/shadow (STY-007/008), motion (STY-041/042).
- If DESIGN.md has no matching token for a value, fall back to the generic Tailwind mapping tables below and flag it as 🔶 Unsafe for user review.
- If `./DESIGN.md` does NOT exist, use the generic mapping tables below as before — no error.

---

## Modes

| Mode | Command | Scope |
|------|---------|-------|
| **Full** | `/autofix` | All violations in all source files |
| **Changed** | `/autofix --changed` | Only git-changed files |
| **Category** | `/autofix --category typescript` | Only fixes for a specific category |
| **Cherry-pick** | `/autofix TS-001 TW-021 A11Y-040` | Only specific violation IDs |
| **Safe-only** | `/autofix --safe` | Only auto-apply safe fixes, skip unsafe |

### Categories

#### Grouped (fixes everything in the group)

| Category | Aliases | Fix IDs |
|----------|---------|---------|
| `styles` | — | TW-* + DM-* + STY-* |
| `html` | `markup` | A11Y-* + HTML-* |
| `code` | — | TS-* + CODE-* + ANG-* / NX-* / ASTRO-* |
| `performance` | `perf` | PERF-* |

#### Individual (narrow scope)

| Category | Aliases | Fix IDs |
|----------|---------|---------|
| `typescript` | `ts` | TS-* |
| `tailwind` | `tw` | TW-* |
| `darkmode` | `dark` | DM-* |
| `accessibility` | `a11y` | A11Y-* |
| `angular` | `ng` | ANG-* |
| `nextjs` | `next` | NX-* |
| `astro` | — | ASTRO-* |

---

## Fix Registry

Every audit ID maps to a fix strategy: **🔧 Safe** (auto-apply) or **🔶 Unsafe** (ask first).

### TypeScript Fixes

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| TS-002 | `@ts-ignore` | Remove comment, fix underlying type issue |
| TS-008 | `: Function` | Replace with specific signature `(...args: unknown[]) => unknown` or infer from usage |
| TS-009 | `: Object` | Replace with `Record<string, unknown>` |
| TS-025 | `enum X { A, B }` | Convert to `type X = 'a' \| 'b'` (string values) |
| TS-041 | `interface IUser` | Rename to `interface User` (update all references) |
| TS-060 | `import { User }` (type-only) | Convert to `import type { User }` |
| TS-064 | Import order wrong | Reorder: external → internal → types |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| TS-001 | `: any` | Infer proper type from usage context | May need domain knowledge |
| TS-003 | `@ts-expect-error` | Remove and fix type issue | May be intentional |
| TS-004 | `as Type` assertion | Refactor to type guard or narrowing | Logic may change |
| TS-005 | `variable!.prop` | Add null check or refactor to safe access | Flow may differ |
| TS-007 | `: any` → `unknown` | Replace with `unknown` + type narrowing | Requires downstream changes |
| TS-010 | `: {}` | Replace with specific type or `Record<string, unknown>` | Context needed |
| TS-020 | `type X = { ... }` | Convert to `interface X { ... }` | May use intersection/union features |
| TS-080 | Missing return type on export | Add inferred return type | May be complex |
| TS-081 | 4+ params in function | Refactor to options object | API change |
| TS-084 | Floating promise | Add `await` or `void` | Intent unclear |
| TS-100 | Empty catch block | Add `console.error` or rethrow | Error handling decision |

### Tailwind Fixes

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| TW-009 | `style="color: red"` | Replace with `class="text-red-500"` (map to nearest token) |
| TW-061 | `bg-[#3b82f6]` | Replace with `bg-blue-500` (match to Tailwind palette) |
| TW-064 | `p-4 p-4` duplicate | Remove duplicate class |
| TW-081 | `transition-all` | Replace with specific: `transition-colors`, `transition-transform`, `transition-opacity` |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| TW-001–006 | CSS layout/spacing/colors | Move rules to Tailwind utilities in template | May require template restructure |
| TW-007 | Non-animation CSS | Extract to Tailwind utilities | Needs template access |
| TW-008 | Excessive `@apply` | Inline utilities or extract component | Design decision |
| TW-042 | Fixed width containers | Replace with responsive max-width | Layout may break |
| TW-060 | Arbitrary when token exists | Replace with Tailwind token | Verify visual match |
| TW-063 | Conflicting utilities | Remove one of the conflicting classes | Intent unclear |
| TW-067 | Arbitrary z-index | Standardize to z-10/20/30/40/50 scale | May affect stacking |

### Dark Mode Fixes

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| DM-020 | `bg-white` alone | Add `dark:bg-gray-950` |
| DM-020 | `bg-gray-50` alone | Add `dark:bg-gray-900` |
| DM-020 | `bg-gray-100` alone | Add `dark:bg-gray-800` |
| DM-020 | `bg-gray-200` alone | Add `dark:bg-gray-700` |
| DM-021 | `text-gray-900` alone | Add `dark:text-gray-100` |
| DM-021 | `text-gray-800` alone | Add `dark:text-gray-200` |
| DM-021 | `text-gray-700` alone | Add `dark:text-gray-300` |
| DM-021 | `text-gray-600` alone | Add `dark:text-gray-400` |
| DM-021 | `text-gray-500` alone | Add `dark:text-gray-400` |
| DM-021 | `text-black` alone | Add `dark:text-white` |
| DM-022 | `border-gray-200` alone | Add `dark:border-gray-700` |
| DM-022 | `border-gray-300` alone | Add `dark:border-gray-600` |
| DM-023 | `ring-gray-300` alone | Add `dark:ring-gray-600` |
| DM-040 | `bg-white` (no dark) | Add `dark:bg-gray-950` |
| DM-041 | `text-black`/`text-gray-900` (no dark) | Add `dark:text-white`/`dark:text-gray-100` |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| DM-001 | Missing `darkMode` in config | Add `darkMode: 'class'` to tailwind.config | Project decision |
| DM-003 | No theme toggle | Suggest creating toggle component | Feature scope |
| DM-007 | FOUC on dark mode | Add inline script to `<head>` | Requires layout edit |
| DM-042 | Images on transparent bg | Suggest dark variant or `dark:invert` | Design decision |
| DM-043 | SVG hardcoded colors | Replace `fill="#xxx"` with `fill="currentColor"` | May break design |
| DM-062 | Inconsistent dark palette | Standardize to one bg scale | Visual decision |

### Performance Fixes

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| PERF-002 | `import _ from 'lodash'` | Replace with specific: `import debounce from 'lodash/debounce'` |
| PERF-005 | `import { x } from 'lodash'` | Replace with `import x from 'lodash/x'` |
| PERF-072 | `@for` without `track` | Add `track item.id` (or `track $index` if no id) |
| PERF-073 | Missing `OnPush` | Add `changeDetection: ChangeDetectionStrategy.OnPush` to decorator |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| PERF-003 | Heavy lib at top level | Convert to dynamic `import()` | May affect loading |
| PERF-004 | `moment` usage | Replace with `date-fns` or `Intl` | API differences |
| PERF-020 | Eager route import | Convert to `loadComponent`/`loadChildren` | Route config change |
| PERF-030 | Direct component in route | Convert to `loadComponent: () => import(...)` | Route refactor |
| PERF-036 | Unnecessary `'use client'` | Remove directive, convert to Server Component | May need hooks |
| PERF-050 | Raw `<img>` tag | Replace with framework image component | Needs width/height |
| PERF-070 | Function call in template | Extract to `computed()` signal | Logic refactor |
| PERF-074 | Manual `.subscribe()` | Convert to `toSignal()` or `async` pipe | Subscription pattern |
| PERF-090 | Unsubscribed observable | Add `takeUntilDestroyed()` | Lifecycle decision |
| PERF-091 | Unremoved event listener | Add cleanup in `ngOnDestroy`/useEffect cleanup | Lifecycle decision |
| PERF-092 | Uncleared interval/timeout | Add cleanup | Lifecycle decision |
| PERF-104 | `await` in loop | Refactor to `Promise.all()` | Logic may require sequential |

### Accessibility Fixes

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| A11Y-008 | Multiple `<br>` for spacing | Remove `<br>` tags, add Tailwind spacing classes |
| A11Y-020 | `<img>` without `alt` | Add `alt=""` (mark as decorative) — prompt for descriptive alt if informative |
| A11Y-023 | `<svg>` without `aria-hidden` | Add `aria-hidden="true"` (decorative) |
| A11Y-062 | `tabindex > 0` | Change to `tabindex="0"` |
| A11Y-100 | `role="button"` on `<button>` | Remove redundant role |
| A11Y-103 | Decorative icon without `aria-hidden` | Add `aria-hidden="true"` |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| A11Y-001 | `<div onClick>` | Replace with `<button>` | May affect styling |
| A11Y-002 | `<a href="#">` with handler | Replace with `<button>` or add proper href | Navigation decision |
| A11Y-004 | Skipped heading levels | Adjust heading hierarchy | Content structure |
| A11Y-026 | Icon-only element | Add `aria-label` | Needs descriptive text |
| A11Y-040 | Input without label | Add `<label>` or `aria-label` | Needs label text |
| A11Y-041 | Label without `for` | Add `for` attr matching input `id` | May need id generation |
| A11Y-042 | Required field unmarked | Add `required` or `aria-required="true"` | Form validation impact |
| A11Y-043 | Error without `aria-describedby` | Link error message to input | Needs id wiring |
| A11Y-047 | Placeholder as sole label | Add visible `<label>` | Design change |
| A11Y-060 | Empty button | Add text or `aria-label` | Needs descriptive text |
| A11Y-064 | Missing `aria-expanded` | Add `[attr.aria-expanded]="isOpen()"` | Needs state reference |
| A11Y-065 | Modal without focus trap | Add focus trap (CDK or custom) | Implementation scope |
| A11Y-080 | `outline: none` no replacement | Add `focus-visible:ring-2 focus-visible:ring-blue-500` | Design decision |
| A11Y-120 | Color-only indicator | Add icon or text alongside color | Design decision |
| A11Y-123 | No reduced motion handling | Add `motion-reduce:` variants | Animation refactor |

### Angular Fixes

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| ANG-001 | `*ngIf="expr"` | `@if (expr) { ... }` |
| ANG-002 | `*ngFor="let x of items"` | `@for (x of items; track x.id) { ... }` |
| ANG-003 | `*ngSwitch` | `@switch (expr) { @case ... }` |
| ANG-004 | `[ngClass]="{'active': x}"` | `[class.active]="x"` |
| ANG-005 | `[ngStyle]="{'color': x}"` | `[style.color]="x"` |
| ANG-010 | `@Input() prop: T` | `readonly prop = input<T>()` or `input.required<T>()` |
| ANG-011 | `@Output() e = new EventEmitter<T>()` | `readonly e = output<T>()` |
| ANG-012 | `@HostBinding('class.x')` | `host: { '[class.x]': 'expr' }` |
| ANG-013 | `@HostListener('event')` | `host: { '(event)': 'handler()' }` |
| ANG-014 | `standalone: true` | Remove (default since v19) |
| ANG-020 | `constructor(private svc: Svc)` | `private readonly svc = inject(Svc)` |
| ANG-030 | `user.component.ts` | Rename to `user.ts` |
| ANG-031 | `user.service.ts` | Rename to `user.ts` |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| ANG-004 | Complex `[ngClass]` | Split into multiple `[class.x]` | Logic may differ |
| ANG-005 | Complex `[ngStyle]` | Split into `[style.x]` bindings | Multiple properties |
| ANG-020 | Constructor with logic | Move to `inject()` + `afterNextRender()` | Side effects |
| ANG-040 | Component > 200 lines | Suggest split points | Architecture decision |

### Next.js Fixes

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| NX-001 | Unnecessary `'use client'` | Remove directive | May need client hooks |
| NX-002 | Missing `loading.tsx` | Create loading skeleton | Design needed |
| NX-003 | Missing `error.tsx` | Create error boundary | UX decision |
| NX-004 | Raw `<img>` | Replace with `<Image>` from `next/image` | Needs dimensions |

---

## Procedure

### Step 1: Collect Violations

**Option A — After `/audit`**: If audit was already run in this session, reuse the findings.

**Option B — Fresh run**: Internally run the audit sub-skills to collect findings:
1. Launch audit agents in parallel (same as `/audit`)
2. Collect all findings with IDs
3. Don't output the report — just collect

**Option C — Cherry-pick**: If user provides specific IDs (`/autofix TS-001 DM-020`), only scan for those patterns.

### Step 2: Classify & Plan

Split all findings into:

| Category | Action |
|----------|--------|
| 🔧 **Safe** | Apply automatically without asking |
| 🔶 **Unsafe** | Show user what will change, ask for approval |
| 🚫 **Manual** | Cannot be auto-fixed (💡 Suggestions) — list for reference |

### Step 3: Apply Safe Fixes

Process in this order to avoid conflicts:

1. **File renames** (ANG-030, ANG-031) — update all import references
2. **Import fixes** (TS-060, TS-064, PERF-002, PERF-005)
3. **TypeScript fixes** (TS-008, TS-009, TS-025, TS-041)
4. **Angular decorator fixes** (ANG-010–014, ANG-020)
5. **Template fixes** (ANG-001–005, PERF-072, PERF-073)
6. **Tailwind fixes** (TW-009, TW-061, TW-064, TW-081)
7. **Dark mode fixes** (DM-020–023, DM-040, DM-041)
8. **Accessibility fixes** (A11Y-008, A11Y-020, A11Y-023, A11Y-062, A11Y-100, A11Y-103)

For each fix:
1. Read the file
2. Apply the transformation with Edit tool
3. Hooks auto-run Prettier + ESLint after each edit
4. Track what changed

### Step 4: Present Results

Output in checklist format:

```markdown
## ✅ Auto-Fixed ({count})

### TypeScript
- [x] **TS-060** `src/models/user.ts:1` — `import { User }` → `import type { User }`
- [x] **TS-025** `src/models/status.ts:3` — `enum OrderStatus` → `type OrderStatus = 'pending' | 'completed'`

### Tailwind
- [x] **TW-061** `src/components/Badge.tsx:8` — `bg-[#22c55e]` → `bg-green-500`

### Dark Mode
- [x] **DM-020** `src/components/Card.tsx:5` — Added `dark:bg-gray-950` to `bg-white`
- [x] **DM-021** `src/components/Card.tsx:8` — Added `dark:text-gray-100` to `text-gray-900`

### Accessibility
- [x] **A11Y-020** `src/components/Hero.html:12` — Added `alt=""` to decorative image
- [x] **A11Y-023** `src/components/Icon.tsx:3` — Added `aria-hidden="true"` to SVG

---

## 🔶 Needs Your Decision ({count})

1. **TS-001** `src/services/api.ts:42` — `: any` on `response`
   → Suggest: `ApiResponse<User[]>`. Apply? **(y/n)**

2. **A11Y-001** `src/components/Card.tsx:15` — `<div onClick={...}>`
   → Suggest: Replace with `<button class="...">`. Apply? **(y/n)**

3. **PERF-050** `src/components/Hero.html:8` — Raw `<img src="...">`
   → Suggest: `<img [ngSrc]="..." width="800" height="400">`. Apply? **(y/n)**

4. **DM-043** `src/assets/logo.svg` — `fill="#1a1a1a"` hardcoded
   → Suggest: `fill="currentColor"`. Apply? **(y/n)**

**Fix**: all / pick numbers (e.g. 1,3) / skip

---

## 🚫 Manual Review ({count})

These require human judgment — cannot be auto-fixed:

- [ ] **TS-022** `src/models/state.ts` — Consider discriminated unions for state management
- [ ] **TW-066** Project uses 8 color families — consider consolidating palette
- [ ] **A11Y-065** `src/components/Modal.tsx` — Needs focus trap implementation
- [ ] **PERF-101** `src/features/users/user-list.ts` — Load all users without pagination
```

### Step 5: Apply Approved Unsafe Fixes

If user says "all" → apply all unsafe fixes.
If user picks numbers → apply selected.
If user says "skip" → done.

### Step 6: Summary

```markdown
## 📊 Autofix Summary

| Action | Count |
|--------|-------|
| ✅ Auto-fixed | {n} |
| ✅ User-approved & fixed | {n} |
| ⏭️ Skipped (user decision) | {n} |
| 📋 Manual review needed | {n} |
| **Total resolved** | **{n}/{total}** |

{Percentage}% of violations resolved. Run `/audit` again to verify.
```

---

## Dark Mode Auto-Fix Mapping

When applying dark mode pairs, use this standard mapping:

### Backgrounds
| Found | Add |
|-------|-----|
| `bg-white` | `dark:bg-gray-950` |
| `bg-gray-50` | `dark:bg-gray-900` |
| `bg-gray-100` | `dark:bg-gray-800` |
| `bg-gray-200` | `dark:bg-gray-700` |
| `bg-gray-300` | `dark:bg-gray-600` |

### Text
| Found | Add |
|-------|-----|
| `text-black` | `dark:text-white` |
| `text-gray-950` | `dark:text-gray-50` |
| `text-gray-900` | `dark:text-gray-100` |
| `text-gray-800` | `dark:text-gray-200` |
| `text-gray-700` | `dark:text-gray-300` |
| `text-gray-600` | `dark:text-gray-400` |
| `text-gray-500` | `dark:text-gray-400` |

### Borders
| Found | Add |
|-------|-----|
| `border-gray-100` | `dark:border-gray-800` |
| `border-gray-200` | `dark:border-gray-700` |
| `border-gray-300` | `dark:border-gray-600` |

### Rings & Outlines
| Found | Add |
|-------|-----|
| `ring-gray-200` | `dark:ring-gray-700` |
| `ring-gray-300` | `dark:ring-gray-600` |
| `outline-gray-300` | `dark:outline-gray-600` |

### Divides
| Found | Add |
|-------|-----|
| `divide-gray-200` | `dark:divide-gray-700` |
| `divide-gray-300` | `dark:divide-gray-600` |

### Placeholders
| Found | Add |
|-------|-----|
| `placeholder-gray-400` | `dark:placeholder-gray-500` |
| `placeholder-gray-500` | `dark:placeholder-gray-400` |

**Note**: Insert `dark:` variant immediately after the light variant in the class string for readability:
```html
<!-- Good -->
<div class="bg-white dark:bg-gray-950 text-gray-900 dark:text-gray-100">

<!-- Avoid -->
<div class="bg-white text-gray-900 dark:bg-gray-950 dark:text-gray-100">
```

---

## Arbitrary Color → Token Mapping

Common hex-to-Tailwind conversions for TW-061:

| Arbitrary | Tailwind Token |
|-----------|---------------|
| `#ef4444` | `red-500` |
| `#f97316` | `orange-500` |
| `#eab308` | `yellow-500` |
| `#22c55e` | `green-500` |
| `#3b82f6` | `blue-500` |
| `#6366f1` | `indigo-500` |
| `#8b5cf6` | `violet-500` |
| `#a855f7` | `purple-500` |
| `#ec4899` | `pink-500` |
| `#14b8a6` | `teal-500` |
| `#06b6d4` | `cyan-500` |
| `#f8fafc` | `slate-50` |
| `#f1f5f9` | `slate-100` |
| `#e2e8f0` | `slate-200` |
| `#333333`, `#334155` | `slate-700` |
| `#1e293b` | `slate-800` |
| `#0f172a` | `slate-900` |
| `#ffffff` | `white` |
| `#000000` | `black` |

For non-exact matches, find the nearest Tailwind token and note the difference.

---

## New v3.0 Fixes

### TypeScript v3.0 Additions

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| TS-011 | `const x: number = 0` | Remove redundant annotation → `const x = 0` |
| TS-048 | `UserProfile.ts` | Rename to `user-profile.ts` (update all imports) |
| TS-067 | `export { User }` (type-only in barrel) | Convert to `export type { User }` |
| TS-104 | `throw 'message'` | Convert to `throw new Error('message')` |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| TS-012 | Type annotation on config | Use `satisfies` for validation with narrowing | May change behavior |
| TS-028 | Config with `as const` or annotation | Refactor to `satisfies Type` | May affect downstream |
| TS-029 | `userId: string` at boundary | Introduce branded type `UserId` | Requires new type + factory |
| TS-030 | String patterns unchecked | Add template literal type | May be over-engineering |
| TS-086 | Function with side effects | Suggest pure refactor | Logic change |
| TS-087 | Mutating param array/object | Add `readonly` to param type | May break callers |
| TS-121 | Missing `isolatedModules` | Add to tsconfig | May surface new errors |
| TS-122 | Missing `noUncheckedIndexedAccess` | Add to tsconfig | Requires null checks on indexes |

### Tailwind v3.0 Additions

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| TW-068 | `focus:ring-2` on button/link | Replace with `focus-visible:ring-2` |
| TW-084 | `animate-*` without motion-reduce | Add `motion-reduce:animate-none` |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| TW-010 | Custom CSS class not in @layer | Wrap in `@layer components { }` | CSS structure change |
| TW-050 | Viewport breakpoints on reusable component | Convert to `@container` + `@sm:` etc. | Requires parent `@container` |
| TW-051 | `@sm:` without `@container` parent | Add `@container` to parent | Template structure change |
| TW-085 | Animating width/height/top/left | Refactor to `transform` + `opacity` | Animation logic change |
| TW-105 | `tailwind.config.js` in v4 project | Migrate to `@theme {}` in CSS | Config restructure |
| TW-106 | Hardcoded values in custom CSS | Replace with `var(--color-*)` tokens | Requires theme setup |

### Dark Mode v3.0 Additions

#### 🔧 Safe (Auto-Apply)

| ID | Pattern | Fix |
|----|---------|-----|
| DM-029 | `from-gray-100` alone | Add `dark:from-gray-800` |
| DM-029 | `to-gray-200` alone | Add `dark:to-gray-700` |
| DM-051 | Skeleton `bg-gray-200` alone | Add `dark:bg-gray-700` |

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| DM-008 | Hardcoded colors for theming | Introduce CSS custom properties | Architecture change |
| DM-050 | Light focus ring on dark bg | Change to `focus-visible:ring-blue-400` | Design decision |
| DM-064 | Hex/rgb custom colors | Convert to oklch in `@theme` | v4 migration |
| DM-065 | `bg-blue-600` for semantic use | Create `bg-primary` semantic token | Design system change |

### Styles v3.0 Additions

#### 🔶 Unsafe (Ask First)

| ID | Pattern | Proposed Fix | Why ask? |
|----|---------|-------------|----------|
| STY-016 | Repeated custom values | Extract to `@theme` block | Config change |
| STY-031 | `pl-*`/`pr-*` for padding | Convert to `ps-*`/`pe-*` (logical properties) | RTL support decision |
| STY-032 | Viewport breakpoints on component | Convert to `@container` queries | Template restructure |
| STY-049 | `transition-all` overuse | Replace with specific property transition | Verify what animates |
| STY-050 | Combined transform classes | Split to individual `scale-*`, `rotate-*`, `translate-*` | Verify composition |

---

## Important Rules

1. **Never break working code** — if unsure about a transformation, classify as 🔶 Unsafe
2. **Fix order matters**: renames → imports → types → decorators → templates → styles → a11y
3. **One file at a time** — read → edit → let hooks run → next file
4. **Track everything** — output a complete summary with checklist
5. **Don't fix test files** unless explicitly asked (`.spec.ts`, `.test.ts`)
6. **Preserve comments** — don't remove `// TODO` or meaningful annotations
7. **Respect scope** — `--changed` mode only touches git-changed files
8. **Dark mode placement** — insert `dark:` variant right after its light counterpart
9. **Verify after rename** — when renaming files, update ALL imports referencing the old path
10. **No side effects** — fixes should be purely syntactic/structural, never change behavior
