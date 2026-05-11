---
name: migrate
description: >
  Detects legacy patterns and migrates code to modern conventions.
  Trigger: When user runs /migrate, asks to modernize code, or wants to update patterns.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
allowed-tools: Read, Edit, Glob, Grep, Bash, Agent
---

## When to Use

- User runs `/migrate` or `/migrate --scan`
- User says "modernize", "update patterns", "migrate to new API"
- After a framework upgrade (e.g., Angular 17 → 19)
- When legacy patterns are detected across the project

---

## Modes

| Mode | Command | What it does |
|------|---------|-------------|
| **Scan** | `/migrate --scan` | Report only — shows what needs migration, no changes |
| **Apply** | `/migrate` | Scan + apply migrations with user confirmation |
| **Targeted** | `/migrate angular` | Only run migrations for a specific framework |

**Default**: `/migrate` runs scan first, shows plan, then applies after confirmation.

---

## Migration Catalog

### Angular Migrations

#### Priority 1 — Control Flow (Template)

| Legacy | Modern | Auto-fix? |
|--------|--------|-----------|
| `*ngIf="expr"` | `@if (expr) { }` | ✅ Safe |
| `*ngIf="expr; else tmpl"` | `@if (expr) { } @else { }` | ✅ Safe |
| `*ngFor="let x of items"` | `@for (x of items; track x.id) { }` | ⚠️ Needs track expr |
| `*ngFor` with `trackBy` fn | `@for` with inline `track` | ✅ Safe |
| `*ngSwitch` / `*ngSwitchCase` | `@switch` / `@case` | ✅ Safe |
| `<ng-template #ref>` (for else) | Inline `@else` block | ✅ Safe |

#### Priority 2 — Component API

| Legacy | Modern | Auto-fix? |
|--------|--------|-----------|
| `@Input() prop: T` | `readonly prop = input<T>()` | ✅ Safe |
| `@Input({ required: true })` | `readonly prop = input.required<T>()` | ✅ Safe |
| `@Input({ transform: booleanAttribute })` | `readonly prop = input(false, { transform: booleanAttribute })` | ✅ Safe |
| `@Output() event = new EventEmitter<T>()` | `readonly event = output<T>()` | ✅ Safe |
| `@HostBinding('class.x')` | `host: { '[class.x]': 'expr' }` | ✅ Safe |
| `@HostListener('event')` | `host: { '(event)': 'fn()' }` | ✅ Safe |
| `standalone: true` | Remove (default) | ✅ Safe |

#### Priority 3 — Dependency Injection

| Legacy | Modern | Auto-fix? |
|--------|--------|-----------|
| `constructor(private svc: Svc)` | `private readonly svc = inject(Svc)` | ⚠️ Check constructor body |
| `constructor(private svc: Svc) { logic }` | `inject()` + move logic to afterNextRender/OnInit | ⚠️ Manual review |

#### Priority 4 — Binding Syntax

| Legacy | Modern | Auto-fix? |
|--------|--------|-----------|
| `[ngClass]="{ 'cls': cond }"` | `[class.cls]="cond"` | ✅ When single class |
| `[ngClass]="complexExpr"` | Multiple `[class.x]` bindings | ⚠️ May need split |
| `[ngStyle]="{ 'prop': val }"` | `[style.prop]="val"` | ✅ When single prop |

#### Priority 5 — Signals Migration

| Legacy | Modern | Auto-fix? |
|--------|--------|-----------|
| `property = value` (mutable state) | `property = signal(value)` | ⚠️ Broad impact |
| `get derived()` | `derived = computed(() => ...)` | ⚠️ Check usages |
| Subscription + BehaviorSubject | `toSignal()` | ⚠️ Architecture change |

#### Priority 6 — File Naming

| Legacy | Modern | Auto-fix? |
|--------|--------|-----------|
| `*.component.ts` | `*.ts` | ✅ Safe (update imports) |
| `*.service.ts` | `*.ts` | ✅ Safe (update imports) |
| `*Component` class name | Descriptive name | ⚠️ Convention varies |

### TypeScript Migrations

| Legacy | Modern | Auto-fix? |
|--------|--------|-----------|
| `enum Foo { A, B }` | `type Foo = 'a' \| 'b'` | ⚠️ Check runtime usage |
| `any` | Proper type | ⚠️ Needs context |
| `.then().catch()` | `async/await` | ⚠️ Error handling may differ |
| `type Obj = { ... }` (plain object) | `interface Obj { ... }` | ✅ Safe |

### Next.js Migrations

| Legacy | Modern | Auto-fix? |
|--------|--------|-----------|
| `pages/` router | `app/` router | ❌ Manual (architecture) |
| `getServerSideProps` | Server Component | ❌ Manual |
| `getStaticProps` | `generateStaticParams` + Server Component | ❌ Manual |
| `next/head` | `metadata` export | ⚠️ Needs restructure |
| `<img>` | `<Image>` from `next/image` | ✅ Safe |

---

## Procedure

### Step 1: Scan for Legacy Patterns

For each applicable migration category, grep the codebase:

```bash
# Angular control flow
grep -rnE "\*ng(If|For|Switch)" src/ --include="*.html"

# Legacy decorators
grep -rnE "@(Input|Output|HostBinding|HostListener)\(" src/ --include="*.ts"

# Constructor injection
grep -rnE "constructor\s*\([^)]*\b(private|protected|readonly)" src/ --include="*.ts"

# File naming
find src/ -name "*.component.ts" -o -name "*.service.ts"
```

### Step 2: Build Migration Plan

Group findings by priority and safety:

```markdown
## 📋 Migration Plan

### Auto-Migrate (Safe) — {count} changes
- 12x `*ngIf` → `@if` across 5 files
- 8x `@Input()` → `input()` across 3 files
- 4x `standalone: true` → remove across 4 files

### Needs Review — {count} changes
- 3x `*ngFor` needs `track` expression
- 2x constructor injection has logic in constructor body
- 1x complex `[ngClass]` with multiple conditions

### Manual Migration — {count} changes
- Signal migration for UserService (state management)
- Router migration from pages/ to app/

Proceed with auto-migrations? (yes / pick / scan-only)
```

### Step 3: Apply Migrations

Process in priority order (1 → 6). For each file:

1. Read the full file
2. Apply all safe transformations for that file
3. Let hooks run (Prettier + ESLint)
4. Move to next file

**For unsafe migrations**: Show the before/after diff and ask for confirmation.

### Step 4: Post-Migration Verification

After all migrations:
- Run `npx ng build --dry-run` or type-check (`npx tsc --noEmit`) if available
- Verify no import paths are broken
- Report final summary

---

## Migration Report Format

```markdown
# 🔄 Migration Report — {Project Name}

**Date**: {date} | **Framework**: {framework}

## Summary

| Category | Found | Migrated | Remaining |
|----------|-------|----------|-----------|
| Control Flow | 15 | 12 | 3 (need review) |
| Component API | 10 | 10 | 0 |
| DI | 5 | 3 | 2 (constructor logic) |
| Bindings | 4 | 2 | 2 (complex) |
| File Naming | 8 | 8 | 0 |

## Files Changed

- `src/app/features/users/user-list.html` — 4 migrations
- `src/app/features/users/user-card.ts` — 2 migrations
- ...

## Remaining Items (Manual)

1. `user-data.ts:25` — Constructor has initialization logic, needs manual review
2. ...
```

---

## Important Rules

- **Scan before apply** — always show the plan first
- **Safe first** — apply auto-fixable items, then present unsafe ones
- **One file at a time** — avoid merge conflicts with hooks
- **Verify imports** — file renames must update all import paths
- **Skip tests** — don't migrate test files unless asked (`.spec.ts`, `.test.ts`)
- **Track expressions** — `@for` migrations MUST include a `track` expression, never use `track $index` unless the items have no unique identifier
- **Preserve behavior** — migrations must be purely syntactic, never change logic
