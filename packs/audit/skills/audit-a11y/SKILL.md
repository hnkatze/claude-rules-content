---
name: audit-a11y
description: >
  Deep accessibility audit: semantic HTML, ARIA, keyboard navigation, screen readers, color contrast, and WCAG compliance.
  Trigger: Called by /audit orchestrator or standalone via /audit-a11y.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "2.0"
allowed-tools: Read, Glob, Grep, Bash
---

## When to Use

- Called by `/audit` as a sub-skill
- Standalone: `/audit-a11y` on a project
- User asks "check accessibility", "a11y review", "screen reader ok?"

---

## Checks

### Semantic HTML (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| A11Y-001 | No `<div>` with click handlers | `<div (click)=`, `<div onClick=`, `<span @click=` | ❌ Violation |
| A11Y-002 | Buttons for actions, links for nav | `<a>` without `href`, `<a href="#">` with click handler | ❌ Violation |
| A11Y-003 | Landmark elements used | No `<main>`, `<nav>`, `<header>`, `<footer>` in layout | ❌ Violation |
| A11Y-004 | Heading hierarchy | Skipped heading levels (`<h1>` then `<h3>`) | ❌ Violation |
| A11Y-005 | Single `<h1>` per page | Multiple `<h1>` elements or zero | ⚠️ Warning |
| A11Y-006 | Lists for list content | Related items not using `<ul>` / `<ol>` | 💡 Suggestion |
| A11Y-007 | Tables for tabular data | `<div>` grids mimicking tables without table semantics | ⚠️ Warning |
| A11Y-008 | No `<br>` for spacing | Multiple `<br>` tags for layout spacing | ⚠️ Warning |
| A11Y-009 | `<section>` has label | `<section>` without `aria-label` or `aria-labelledby` | ⚠️ Warning |

### Images & Media (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| A11Y-020 | All `<img>` have `alt` | `<img>` without `alt` attribute | ❌ Violation |
| A11Y-021 | Decorative images: `alt=""` | Decorative `<img>` with descriptive alt text | 💡 Suggestion |
| A11Y-022 | Informative alt text | `alt="image"`, `alt="photo"`, `alt="img_001.jpg"` | ⚠️ Warning |
| A11Y-023 | SVG accessibility | `<svg>` without `aria-hidden="true"` or `<title>` | ⚠️ Warning |
| A11Y-024 | Video captions | `<video>` without `<track kind="captions">` | ⚠️ Warning |
| A11Y-025 | Audio transcripts | `<audio>` without linked transcript | 💡 Suggestion |
| A11Y-026 | Icon-only elements labeled | Icon elements (`.icon-*`, `<svg>`, `<i>`) without text or aria-label | ❌ Violation |

### Forms (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| A11Y-040 | Inputs have labels | `<input>` without `<label>`, `aria-label`, or `aria-labelledby` | ❌ Violation |
| A11Y-041 | Labels use `for`/`htmlFor` | `<label>` without `for` attribute linking to input | ⚠️ Warning |
| A11Y-042 | Required fields marked | Required inputs without `required` or `aria-required` | ⚠️ Warning |
| A11Y-043 | Error messages linked | Validation errors without `aria-describedby` pointing to error | ⚠️ Warning |
| A11Y-044 | Error messages use `role="alert"` | Error messages without `role="alert"` or `aria-live` | ⚠️ Warning |
| A11Y-045 | Fieldsets group related fields | Related radio/checkbox groups without `<fieldset>` + `<legend>` | ⚠️ Warning |
| A11Y-046 | Autocomplete attribute | Common fields (name, email, phone) without `autocomplete` | 💡 Suggestion |
| A11Y-047 | No placeholder-only labels | `placeholder` used as sole label (disappears on focus) | ❌ Violation |

### Interactive Elements (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| A11Y-060 | Buttons have accessible name | `<button>` empty or with only icon | ❌ Violation |
| A11Y-061 | Links have accessible name | `<a>` empty or with only icon | ❌ Violation |
| A11Y-062 | No `tabindex > 0` | `tabindex="1"` or higher (disrupts natural tab order) | ❌ Violation |
| A11Y-063 | Custom widgets have role | Custom dropdowns, sliders, tabs without ARIA role | ❌ Violation |
| A11Y-064 | Expandable content has `aria-expanded` | Accordions, dropdowns without `aria-expanded` | ⚠️ Warning |
| A11Y-065 | Modals trap focus | Dialog/modal without focus trap | ❌ Violation |
| A11Y-066 | Modals have `role="dialog"` | Modal elements without proper role | ⚠️ Warning |
| A11Y-067 | Escape closes modals/dropdowns | No escape key handler for overlays | ⚠️ Warning |
| A11Y-068 | Skip navigation link | No "Skip to main content" link | 💡 Suggestion |
| A11Y-069 | Disabled elements explained | `disabled` buttons without tooltip/explanation why | 💡 Suggestion |

### Keyboard Navigation (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| A11Y-080 | No `outline: none` without replacement | CSS `outline: none` or `outline: 0` without focus-visible style | ❌ Violation |
| A11Y-081 | Focus visible on all interactives | Interactive elements without `:focus-visible` styling | ⚠️ Warning |
| A11Y-082 | Custom components keyboard accessible | Custom components with mouse handlers but no keyboard handlers | ❌ Violation |
| A11Y-083 | Tab order logical | `tabindex` values that break logical order | ⚠️ Warning |
| A11Y-084 | Arrow keys in widgets | Tab panels, menus without arrow key navigation | 💡 Suggestion |

### ARIA Usage (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| A11Y-100 | No redundant ARIA | `role="button"` on `<button>`, `role="link"` on `<a>` | ⚠️ Warning |
| A11Y-101 | ARIA ids exist | `aria-labelledby="x"` where `id="x"` doesn't exist | ❌ Violation |
| A11Y-102 | `aria-live` for dynamic content | Dynamic counters, notifications without `aria-live` | ⚠️ Warning |
| A11Y-103 | `aria-hidden` on decorative elements | Decorative icons/images without `aria-hidden="true"` | ⚠️ Warning |
| A11Y-104 | No `aria-hidden` on focusable | `aria-hidden="true"` on element with focusable children | ❌ Violation |
| A11Y-105 | Valid ARIA roles | Made-up roles: `role="card"`, `role="container"` | ❌ Violation |

### Color & Visual (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| A11Y-120 | Color not sole indicator | Success/error shown only by color (no icon, text, or pattern) | ❌ Violation |
| A11Y-121 | Text contrast sufficient | Light text on light bg or dark on dark (check Tailwind combos) | ⚠️ Warning |
| A11Y-122 | Focus indicator visible | Focus ring color too similar to background | ⚠️ Warning |
| A11Y-123 | Motion respects preferences | Animations without `prefers-reduced-motion` handling | ⚠️ Warning |
| A11Y-124 | Text resizable | Fixed `px` font sizes that don't scale with user preferences | ⚠️ Warning |
| A11Y-125 | Touch targets 44x44px minimum | Interactive elements smaller than 44x44 CSS pixels | ⚠️ Warning |

---

## Procedure

### Step 1: Find Template Files

```
Glob: src/**/*.{html,tsx,jsx,astro,vue,svelte}
Exclude: node_modules, dist, .next, .angular
```

### Step 2: Scan Each Category

Run checks per category using Grep/Read:

1. **Semantic HTML** — search for anti-patterns (`div` with handlers, heading gaps)
2. **Images** — find all `<img>`, `<svg>`, check for `alt` and labels
3. **Forms** — find all `<input>`, `<select>`, `<textarea>`, check labels
4. **Interactive** — find buttons, links, custom components, check names
5. **Keyboard** — search CSS for `outline: none`, check focus styles
6. **ARIA** — validate aria attributes, check for redundant/invalid roles
7. **Visual** — check color-only indicators, animation handling

### Step 3: Return Findings

```
- [ ] ❌ **A11Y-001** `src/components/Card.tsx:15` — `<div onClick={...}>` → use `<button>`.
- [ ] ❌ **A11Y-040** `src/components/LoginForm.tsx:22` — `<input type="email">` missing label.
- [ ] ⚠️ **A11Y-064** `src/components/Accordion.tsx:8` — Missing `aria-expanded` on toggle button.
- [ ] 💡 **A11Y-068** `src/layouts/MainLayout.tsx:3` — No skip navigation link.
```

---

## Common Contrast Issues (Tailwind)

Flag these text/background combinations:

| Combo | Issue |
|-------|-------|
| `text-gray-400` on `bg-white` | Fails WCAG AA (3.0:1) |
| `text-gray-300` on `bg-gray-50` | Fails WCAG AA |
| `text-yellow-500` on `bg-white` | Fails WCAG AA |
| `text-gray-500` on `bg-gray-100` | Borderline — warn |
| `text-white` on `bg-yellow-400` | Fails WCAG AA |
| `text-white` on `bg-orange-400` | Borderline — warn |

In dark mode:
| Combo | Issue |
|-------|-------|
| `dark:text-gray-600` on `dark:bg-gray-900` | Fails WCAG AA |
| `dark:text-gray-500` on `dark:bg-gray-800` | Borderline — warn |

---

## Notes

- **Framework components**: If using PrimeNG, shadcn, etc., they handle much of the ARIA — focus on the custom code
- **Test files**: Skip `.spec.ts`, `.test.ts`
- **Generated code**: Skip code generated by tools (swagger codegen, etc.)
- **Layout components**: Check landmark usage in layout files, not every component
- **Heading hierarchy**: Check at page level (route components), not isolated components
- **Focus management**: Pay special attention to modals, drawers, and route transitions
