---
name: audit-tailwind
description: >
  Deep Tailwind CSS v4 audit: utility-first compliance, dark mode, responsive, container queries,
  cascade layers, consistency, and anti-patterns.
  Trigger: Called by /audit orchestrator or standalone via /audit-tailwind.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "3.0"
allowed-tools: Read, Glob, Grep, Bash
---

## When to Use

- Called by `/audit` as a sub-skill
- Standalone: `/audit-tailwind` on a project
- User asks "check my styles", "review Tailwind usage", "dark mode ok?"

---

## Checks

### Utility-First Compliance (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| TW-001 | No CSS for layout | CSS with `display:`, `flex`, `grid`, `position` | ❌ Violation |
| TW-002 | No CSS for spacing | CSS with `margin`, `padding`, `gap` | ❌ Violation |
| TW-003 | No CSS for colors | CSS with `color:`, `background-color:`, `border-color:` (outside keyframes) | ❌ Violation |
| TW-004 | No CSS for typography | CSS with `font-size`, `font-weight`, `line-height`, `text-align` | ❌ Violation |
| TW-005 | No CSS for borders | CSS with `border-radius`, `border-width`, `border-style` | ❌ Violation |
| TW-006 | No CSS for shadows | CSS with `box-shadow` (outside keyframes) | ❌ Violation |
| TW-007 | CSS files only have @keyframes | CSS files with non-animation, non-`@layer`, non-`@theme` rules | ❌ Violation |
| TW-008 | No `@apply` abuse | Excessive `@apply` usage (more than 3 utilities) | ⚠️ Warning |
| TW-009 | No inline `style=""` for Tailwind-able props | `style="color:..."`, `style="margin:..."` | ❌ Violation |
| TW-010 | Use `@layer components` for abstractions | Custom CSS classes not inside `@layer components` or `@layer utilities` | ⚠️ Warning |

### Dark Mode (Critical ❌)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| TW-020 | Dark mode variants present | Components without `dark:` variants on colors | ❌ Violation |
| TW-021 | No hardcoded light colors | `bg-white`, `text-black` without `dark:` pair | ❌ Violation |
| TW-022 | Dark mode on backgrounds | `bg-{color}` without corresponding `dark:bg-{color}` | ❌ Violation |
| TW-023 | Dark mode on text | `text-{color}` without corresponding `dark:text-{color}` | ❌ Violation |
| TW-024 | Dark mode on borders | `border-{color}` without `dark:border-{color}` | ⚠️ Warning |
| TW-025 | Dark mode on rings/outlines | `ring-{color}` without `dark:ring-{color}` | ⚠️ Warning |
| TW-026 | Dark mode on placeholders | `placeholder-{color}` without `dark:placeholder-{color}` | 💡 Suggestion |
| TW-027 | Dark mode on divide colors | `divide-{color}` without `dark:divide-{color}` | 💡 Suggestion |
| TW-028 | Dark mode strategy configured | `tailwind.config` or `@theme` missing dark mode setup | ❌ Violation |
| TW-029 | No `!important` for dark overrides | `dark:!bg-...` or similar forced overrides | ⚠️ Warning |

### Responsive Design (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| TW-040 | Mobile-first approach | `max-sm:`, `max-md:` used instead of `sm:`, `md:` | ⚠️ Warning |
| TW-041 | Responsive breakpoints present | Layouts without `sm:`/`md:`/`lg:` variants | ⚠️ Warning |
| TW-042 | No fixed widths on containers | `w-[800px]` or `w-96` on main containers | ⚠️ Warning |
| TW-043 | Grid responsive | `grid-cols-{n}` (n>1) without responsive variants | ⚠️ Warning |
| TW-044 | Text sizing responsive | Large text (`text-3xl`+) without responsive scaling | 💡 Suggestion |
| TW-045 | Touch targets | Interactive elements without min 44px tap area | ⚠️ Warning |
| TW-046 | Hidden elements responsive | `hidden` without responsive show justified | 💡 Suggestion |

### Container Queries (v4) (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| TW-050 | Use container queries for component-level responsive | Viewport breakpoints on reusable components that should use `@container` | 💡 Suggestion |
| TW-051 | Container parent declared | `@sm:`, `@md:` used without `@container` parent | ❌ Violation |
| TW-052 | Named containers for nesting | Nested `@container` without names causing ambiguity | ⚠️ Warning |
| TW-053 | Prefer container over viewport for cards/widgets | Cards inside flexible layouts using `sm:` instead of `@sm:` | 💡 Suggestion |

### Consistency & Patterns (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| TW-060 | No arbitrary values when token exists | `text-[14px]` when `text-sm` exists | ⚠️ Warning |
| TW-061 | No arbitrary colors | `bg-[#ff0000]`, `text-[#333]` (use theme colors) | ⚠️ Warning |
| TW-062 | Consistent spacing scale | Mixed spacing: `p-3` and `p-[13px]` nearby | ⚠️ Warning |
| TW-063 | No conflicting utilities | `flex block` on same element, `hidden flex` | ❌ Violation |
| TW-064 | No duplicate utilities | `p-4 p-4` repeated class | ⚠️ Warning |
| TW-065 | Consistent rounded values | Mix of `rounded-md`, `rounded-lg`, `rounded-xl` without pattern | 💡 Suggestion |
| TW-066 | Color palette consistency | More than 5-6 distinct color families used | 💡 Suggestion |
| TW-067 | Z-index scale | Arbitrary z-indexes: `z-[999]`, `z-[50]` scattered | ⚠️ Warning |
| TW-068 | Use `focus-visible:` over `focus:` | `focus:ring` instead of `focus-visible:ring` on buttons/links | 💡 Suggestion |
| TW-069 | Consistent state patterns | Some buttons with `hover:` transition, others without | ⚠️ Warning |

### Performance (Important ⚠️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| TW-080 | No excessive class strings | Elements with 20+ Tailwind classes (extract component) | ⚠️ Warning |
| TW-081 | Transition specificity | `transition-all` when `transition-colors` or `transition-transform` suffices | 💡 Suggestion |
| TW-082 | No `*` selectors in CSS | CSS with `* { }` selectors | ⚠️ Warning |
| TW-083 | Content config correct | Content paths cover all template files | ❌ Violation |
| TW-084 | Reduced motion respected | Animations without `motion-reduce:` variant | ⚠️ Warning |
| TW-085 | No layout-triggering animations | Animating `width`, `height`, `top`, `left` instead of `transform`/`opacity` | ⚠️ Warning |
| TW-086 | `will-change` used sparingly | `will-change-*` on many elements (causes layer promotion) | ⚠️ Warning |

### Tailwind Config / Theme (Setup ⚙️)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| TW-100 | Config or @theme exists | No `tailwind.config.*` and no `@theme` block in CSS | ❌ Violation |
| TW-101 | Content paths configured | `content: []` empty or missing paths (v3) | ❌ Violation |
| TW-102 | Theme extension used | Direct `theme: {}` override instead of `theme.extend` (v3) | ⚠️ Warning |
| TW-103 | Custom colors in config/theme | Hardcoded hex/rgb colors in templates instead of theme tokens | 💡 Suggestion |
| TW-104 | Plugins registered | Common plugins not registered (forms, typography) | 💡 Suggestion |
| TW-105 | v4 CSS-first config preferred | `tailwind.config.js` exists but could use `@theme` (v4 project) | 💡 Suggestion |
| TW-106 | Design tokens use CSS variables | Hardcoded values instead of `var(--color-*)` in custom CSS | ⚠️ Warning |

---

## Procedure

### Step 1: Detect Tailwind Version & Config

```
Config v3: Glob tailwind.config.{js,ts,mjs,cjs}
Config v4: Grep "@theme" in src/**/*.css
Version: Check package.json for tailwindcss version
Templates: Glob src/**/*.{html,tsx,jsx,astro,vue,svelte}
Styles: Glob src/**/*.css
```

Determine:
- v3 (config file) vs v4 (`@theme` block)
- Dark mode strategy (class/media/selector/none)
- Custom colors, spacing, fonts defined
- Content paths (v3)
- Plugins

### Step 2: Scan Templates

For each template file:
1. Extract all class attributes / className values
2. Check for dark mode pairs on every color utility
3. Check for responsive variants on layouts
4. Check for container query usage on reusable components
5. Check for arbitrary values vs available tokens
6. Check for conflicting/duplicate utilities
7. Check for `motion-reduce:` on animated elements
8. Check for `focus-visible:` vs `focus:` on interactive elements

### Step 3: Scan CSS Files

For each CSS file:
1. Check if it only contains `@keyframes`, `@tailwind`/`@import "tailwindcss"`, `@layer`, `@theme`
2. Flag any layout/spacing/color properties outside animations and layers
3. Check `@layer components` usage is appropriate
4. Verify CSS variables reference theme tokens

### Step 4: Return Findings

```
- [ ] ❌ **TW-021** `src/components/Card.tsx:12` — `bg-white` without `dark:` pair. Add `dark:bg-gray-950`.
- [ ] ⚠️ **TW-061** `src/components/Button.tsx:8` — `bg-[#3b82f6]` → use `bg-blue-500`.
- [ ] 💡 **TW-050** `src/components/ProductCard.tsx:3` — reusable card uses `md:grid-cols-2` → consider `@container` + `@md:grid-cols-2`.
- [ ] ⚠️ **TW-084** `src/components/Modal.tsx:15` — `animate-slide-in` without `motion-reduce:animate-none`.
```

---

## Dark Mode Pair Reference

| Light | Dark Equivalent |
|-------|----------------|
| `bg-white` | `dark:bg-gray-950` or `dark:bg-slate-950` |
| `bg-gray-50` | `dark:bg-gray-900` |
| `bg-gray-100` | `dark:bg-gray-800` |
| `text-gray-900` | `dark:text-gray-100` or `dark:text-white` |
| `text-gray-700` | `dark:text-gray-300` |
| `text-gray-500` | `dark:text-gray-400` |
| `border-gray-200` | `dark:border-gray-700` |
| `border-gray-300` | `dark:border-gray-600` |
| `shadow-md` | `dark:shadow-gray-950/20` or acceptable as-is |
| `ring-gray-300` | `dark:ring-gray-600` |
| `divide-gray-200` | `dark:divide-gray-700` |

### Exceptions (Don't Flag)

- Brand colors that stay the same in both modes
- Elements inside `dark:hidden` containers
- Semantic color classes: `bg-primary`, `text-accent` (CSS var theming)
- SVG fill/stroke using `currentColor`
- Opacity variants used for overlays: `bg-black/10`

---

## Notes

- **Don't flag utility-framework CSS**: Tailwind's own generated classes, base/components/utilities layers
- **`@apply` is ok** for 1-2 utilities in component libraries — flag only 3+
- **Arbitrary values are ok** when no token exists (e.g., `max-w-[calc(100%-2rem)]`)
- **Dark mode is optional** if config says no dark mode and user confirms
- **Responsive is contextual** — not every element needs responsive variants
- **Container queries** — suggest for reusable components, not page-level layouts
- **v3 vs v4**: Adjust checks based on detected version. Don't flag v3 projects for missing `@theme`
