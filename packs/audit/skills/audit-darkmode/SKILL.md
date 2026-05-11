---
name: audit-darkmode
description: >
  Dedicated dark mode audit: validates color pairing, theme config (v3 + v4), contrast ratios,
  CSS variable theming, oklch colors, and common pitfalls.
  Trigger: Called by /audit orchestrator, /audit-tailwind, or standalone via /audit-darkmode.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "3.0"
allowed-tools: Read, Glob, Grep, Bash
---

## When to Use

- Standalone: `/audit-darkmode` on a project
- Called by `/audit-tailwind` for dark mode section
- User asks "check dark mode", "dark theme ok?", "dark mode missing?"

---

## Checks

### Configuration (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| DM-001 | Dark mode strategy set | No `darkMode` in config (v3) or no dark theme setup (v4) | ❌ Violation |
| DM-002 | Strategy is `class` or `selector` | `darkMode: 'media'` when app has a toggle (needs `class`) | ⚠️ Warning |
| DM-003 | Theme toggle exists | No dark mode toggle component found | ⚠️ Warning |
| DM-004 | Dark class applied at root | No `dark` class toggle on `<html>` or `<body>` | ⚠️ Warning |
| DM-005 | Persisted preference | No localStorage/cookie for dark mode preference | 💡 Suggestion |
| DM-006 | System preference respected | No `prefers-color-scheme` media query or `window.matchMedia` | 💡 Suggestion |
| DM-007 | No FOUC on dark mode | Dark mode flash on page load (no inline script to set class early) | ⚠️ Warning |
| DM-008 | CSS variables for theming | Hardcoded Tailwind colors instead of CSS custom properties for theme switching | 💡 Suggestion |

### Color Pairing (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| DM-020 | Background colors paired | `bg-{color}` without `dark:bg-{color}` | ❌ Violation |
| DM-021 | Text colors paired | `text-{color}` without `dark:text-{color}` | ❌ Violation |
| DM-022 | Border colors paired | `border-{color}` without `dark:border-{color}` | ⚠️ Warning |
| DM-023 | Ring colors paired | `ring-{color}` without `dark:ring-{color}` | ⚠️ Warning |
| DM-024 | Divide colors paired | `divide-{color}` without `dark:divide-{color}` | 💡 Suggestion |
| DM-025 | Placeholder colors paired | `placeholder-{color}` without `dark:placeholder-{color}` | 💡 Suggestion |
| DM-026 | Shadow colors appropriate | `shadow-{color}` that looks wrong in dark mode | ⚠️ Warning |
| DM-027 | Outline colors paired | `outline-{color}` without `dark:outline-{color}` | 💡 Suggestion |
| DM-028 | Accent colors paired | `accent-{color}` without `dark:accent-{color}` | 💡 Suggestion |
| DM-029 | Gradient stops paired | `from-{color}` / `via-{color}` / `to-{color}` without `dark:` pair | ⚠️ Warning |

### Common Pitfalls (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| DM-040 | No white bg without dark pair | `bg-white` missing `dark:bg-*` | ❌ Violation |
| DM-041 | No black text without dark pair | `text-black` or `text-gray-900` missing `dark:text-*` | ❌ Violation |
| DM-042 | Images with transparency | Images that assume light background (white logo on transparent) | ⚠️ Warning |
| DM-043 | SVG fill/stroke hardcoded | SVGs with hardcoded `fill="#000"` or light colors | ⚠️ Warning |
| DM-044 | Box shadows in dark mode | Heavy shadows on dark backgrounds (invisible or ugly) | 💡 Suggestion |
| DM-045 | Form elements styled | Native form inputs without dark mode overrides | ⚠️ Warning |
| DM-046 | Scrollbar styled | Custom scrollbar without dark variants | 💡 Suggestion |
| DM-047 | Selection colors | `::selection` styled without dark variant | 💡 Suggestion |
| DM-048 | Color-on-color readability | Light text on slightly darker bg → poor contrast in dark mode | ⚠️ Warning |
| DM-049 | Third-party widget styles | Embedded widgets (maps, iframes) not matching dark theme | 💡 Suggestion |
| DM-050 | Focus ring visibility | Focus rings using light colors invisible on dark backgrounds | ⚠️ Warning |
| DM-051 | Skeleton/placeholder colors | Skeleton loaders using `bg-gray-200` without `dark:bg-gray-700` | ⚠️ Warning |

### Semantic Colors & Theming (Best Practice 💡)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| DM-060 | Use CSS custom properties | Hardcoded color values instead of CSS vars for theming | 💡 Suggestion |
| DM-061 | Design tokens in config/theme | Colors not defined in config or `@theme` | 💡 Suggestion |
| DM-062 | Consistent dark palette | More than 3 different "dark background" values used | ⚠️ Warning |
| DM-063 | Color hierarchy maintained | Dark mode doesn't preserve visual hierarchy (primary/secondary/muted) | ⚠️ Warning |
| DM-064 | oklch for custom colors | Custom theme colors using hex/rgb instead of oklch (v4) | 💡 Suggestion |
| DM-065 | Semantic color naming | Using raw colors (`bg-blue-600`) for semantic purposes (should be `bg-primary`) | 💡 Suggestion |

---

## Procedure

### Step 1: Check Configuration

1. Detect Tailwind version (v3 config vs v4 `@theme`)
2. Read dark mode strategy setting
3. Search for dark mode toggle component
4. Check root layout for `dark` class handling
5. Check for preference persistence logic
6. Check for FOUC prevention script

### Step 2: Extract Color Utilities

For each template file:
1. Extract all Tailwind color-related classes
2. Group by element/component
3. Check each has a `dark:` counterpart

**Color utility patterns to extract:**
```
bg-{color}-{shade}       text-{color}-{shade}
border-{color}-{shade}   ring-{color}-{shade}
divide-{color}-{shade}   placeholder-{color}-{shade}
shadow-{color}-{shade}   outline-{color}-{shade}
accent-{color}-{shade}   from-{color}-{shade}
via-{color}-{shade}      to-{color}-{shade}
decoration-{color}-{shade}
```

### Step 3: Analyze Pairing

For each color utility found:
1. Check if a `dark:` variant exists on the same element
2. If parent has `dark:hidden`, skip children
3. If using semantic/CSS-var colors, check if var changes in dark mode
4. Track unpaired utilities with file:line

### Step 4: Check Assets

1. Scan for images that might need dark variants (logos, illustrations)
2. Check SVGs for hardcoded colors vs `currentColor`
3. Look for conditional rendering based on dark mode

### Step 5: Return Findings

```
- [ ] ❌ **DM-020** `src/components/Card.tsx:5` — `bg-white` without dark pair. Add `dark:bg-gray-950`.
- [ ] ⚠️ **DM-043** `src/assets/logo.svg` — Hardcoded `fill="#1a1a1a"` → use `currentColor`.
- [ ] 💡 **DM-065** `src/components/Button.tsx` — `bg-blue-600` used for primary action → consider semantic `bg-primary`.
```

---

## Exceptions (Don't Flag)

- **Semantic color classes**: `bg-primary`, `text-accent` — change via CSS vars
- **Brand colors**: Intentionally same in both modes
- **Elements inside `dark:hidden`**: Already hidden in dark mode
- **Decorative elements**: Pure visual flourishes with `aria-hidden="true"`
- **Gradient stops**: Complex gradients may be intentionally same
- **Opacity variants**: `bg-black/10` used for overlay effects
- **Projects without dark mode**: If config says no dark mode and user confirms, skip DM-020+ checks

---

## Recommended Dark Palette

### Backgrounds
| Light | Dark |
|-------|------|
| `bg-white` | `dark:bg-gray-950` or `dark:bg-slate-950` |
| `bg-gray-50` | `dark:bg-gray-900` |
| `bg-gray-100` | `dark:bg-gray-800` |
| `bg-gray-200` | `dark:bg-gray-700` |

### Text
| Light | Dark |
|-------|------|
| `text-gray-950` | `dark:text-gray-50` |
| `text-gray-900` | `dark:text-gray-100` |
| `text-gray-700` | `dark:text-gray-300` |
| `text-gray-500` | `dark:text-gray-400` |

### Borders
| Light | Dark |
|-------|------|
| `border-gray-200` | `dark:border-gray-700` |
| `border-gray-300` | `dark:border-gray-600` |

### Surfaces (Cards, Modals)
| Light | Dark |
|-------|------|
| `bg-white shadow-md` | `dark:bg-gray-900 dark:shadow-gray-950/50` |
| `bg-gray-50 border` | `dark:bg-gray-800 dark:border-gray-700` |

### CSS Variable Theming Pattern (v4 Recommended)

```css
@theme {
  /* Light mode colors (default) */
  --color-surface: oklch(1 0 0);           /* white */
  --color-surface-alt: oklch(0.98 0 0);    /* gray-50 */
  --color-on-surface: oklch(0.15 0 0);     /* gray-900 */
  --color-on-surface-muted: oklch(0.55 0 0); /* gray-500 */
  --color-border: oklch(0.87 0 0);         /* gray-200 */
}

/* Dark overrides via prefers-color-scheme or .dark class */
.dark {
  --color-surface: oklch(0.13 0 0);        /* gray-950 */
  --color-surface-alt: oklch(0.18 0 0);    /* gray-900 */
  --color-on-surface: oklch(0.93 0 0);     /* gray-100 */
  --color-on-surface-muted: oklch(0.65 0 0); /* gray-400 */
  --color-border: oklch(0.37 0 0);         /* gray-700 */
}
```

Then use in templates:
```html
<div class="bg-surface text-on-surface border-border">
  <!-- Automatically adapts to dark mode via CSS vars -->
</div>
```
