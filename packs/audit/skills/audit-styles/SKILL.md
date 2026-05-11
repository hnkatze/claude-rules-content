---
name: audit-styles
description: >
  Grouped style audit: Tailwind v4 compliance, dark mode, responsive design, container queries,
  visual consistency, color palette, spacing scale, motion, and CSS anti-patterns.
  Combines audit-tailwind + audit-darkmode + responsive + design system checks.
  Trigger: Called by /audit orchestrator or standalone via /audit-styles.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "3.0"
allowed-tools: Read, Glob, Grep, Bash, Agent
---

## When to Use

- Standalone: `/audit-styles` on a project
- User asks "check my styles", "review CSS", "how's my Tailwind?", "dark mode ok?", "responsive?"
- Called by `/audit` as the styles group

---

## Pre-check: Load DESIGN.md if present

**Before running any check, read `./DESIGN.md` at the project root.**

- If `./DESIGN.md` exists, treat it as the **AUTHORITATIVE token set** for this project.
- Extract and cache these sections:
  - **§3 Colors** — palette + semantic tokens (light ↔ dark pairs). Overrides built-in Tailwind defaults.
  - **§5 Spacing** — allowed spacing scale. Any value outside this scale is a violation, not just arbitrary numeric values like `p-[13px]`.
  - **§6 Depth** — allowed radius and shadow tokens. Flag anything outside the documented scale.
  - **§7 Motion** — allowed durations and easings. Flag anything outside the documented scale.
- When DESIGN.md has stricter rules than defaults (e.g. only 3 radius tokens allowed), **apply DESIGN.md's rules, not Tailwind's full range**.
- When flagging a violation that maps to a DESIGN.md token, cite the token name (e.g. `bg-[#3b82f6]` → use `bg-accent-primary` from DESIGN.md §3).
- If `./DESIGN.md` does NOT exist, continue with built-in defaults — no error, no warning.

---

## What This Covers

This is a **grouped audit** that combines all visual/style concerns:

| Area | Check IDs | Source Skill |
|------|-----------|-------------|
| Tailwind utility-first | TW-001 → TW-010 | audit-tailwind |
| Dark mode | DM-001 → DM-063 | audit-darkmode |
| Responsive design | TW-040 → TW-046 | audit-tailwind |
| Container queries (v4) | TW-050 → TW-053 | audit-tailwind |
| Color consistency | TW-060 → TW-069 | audit-tailwind |
| CSS performance | TW-080 → TW-086 | audit-tailwind |
| Tailwind config/theme | TW-100 → TW-106 | audit-tailwind |
| Visual hierarchy | STY-001 → STY-016 | this skill |
| Spacing & layout | STY-020 → STY-032 | this skill |
| Animation & motion | STY-040 → STY-050 | this skill |

---

## Additional Checks (STY-*)

### Visual Hierarchy & Design System (STY-001 → STY-016)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| STY-001 | Consistent font sizes | More than 6 distinct `text-{size}` values across project | ⚠️ Warning |
| STY-002 | Consistent font weights | Scattered `font-{weight}` without pattern | 💡 Suggestion |
| STY-003 | Heading size scale | Headings not following a clear size progression | ⚠️ Warning |
| STY-004 | Color palette bounded | More than 5 color families (excluding gray) in use | ⚠️ Warning |
| STY-005 | Primary/accent colors consistent | Same action color varies between components | ⚠️ Warning |
| STY-006 | Gray scale consistent | Mixing `gray-*` with `slate-*` with `zinc-*` | ⚠️ Warning |
| STY-007 | Border radius consistent | Mix of `rounded-md`, `rounded-lg`, `rounded-xl` without system | 💡 Suggestion |
| STY-008 | Shadow scale consistent | Mix of shadows without hierarchy (sm→md→lg for elevation) | 💡 Suggestion |
| STY-009 | Icon sizing consistent | Icons with varying sizes mixed without pattern | 💡 Suggestion |
| STY-010 | Button styles consistent | Buttons across app don't follow a shared pattern | ⚠️ Warning |
| STY-011 | Input styles consistent | Form inputs with different styling patterns per feature | ⚠️ Warning |
| STY-012 | Card styles consistent | Cards/containers with varying padding, radius, shadow | 💡 Suggestion |
| STY-013 | Link styles consistent | Links with different color/underline patterns | 💡 Suggestion |
| STY-014 | Opacity values standardized | Arbitrary opacity (`opacity-[0.35]`) when tokens exist | ⚠️ Warning |
| STY-015 | Gradient consistency | Gradients using different directions/color combos per component | 💡 Suggestion |
| STY-016 | Design tokens in @theme | Repeated custom values that should be in `@theme` block | 💡 Suggestion |

### Spacing & Layout System (STY-020 → STY-032)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| STY-020 | Spacing scale followed | Arbitrary spacing (`p-[13px]`, `m-[7px]`) when tokens exist | ⚠️ Warning |
| STY-021 | Consistent section spacing | Page sections with varying `py-*` / `my-*` without pattern | 💡 Suggestion |
| STY-022 | Consistent component padding | Similar components with different `p-*` values | ⚠️ Warning |
| STY-023 | Gap used over margin for flex/grid | `flex` children using `mx-*` / `my-*` instead of parent `gap-*` | ⚠️ Warning |
| STY-024 | Container max-width set | Full-width content without `max-w-*` or `container` | ⚠️ Warning |
| STY-025 | Consistent container width | Different `max-w-*` values for similar page layouts | 💡 Suggestion |
| STY-026 | No negative margin hacks | Excessive `-m-*` suggesting layout issues | ⚠️ Warning |
| STY-027 | Grid system consistent | Mix of `grid-cols-*` patterns without system | 💡 Suggestion |
| STY-028 | Stack spacing consistent | Vertical stacks (`space-y-*` or `gap-y-*`) with varying values | 💡 Suggestion |
| STY-029 | Aspect ratios set on media | Images/videos without `aspect-*` causing layout shift | ⚠️ Warning |
| STY-030 | No magic numbers in layout | Arbitrary widths/heights (`w-[347px]`, `h-[89px]`) | ⚠️ Warning |
| STY-031 | Logical properties preferred | Using `pl-*`/`pr-*` instead of `ps-*`/`pe-*` for RTL support | 💡 Suggestion |
| STY-032 | Container queries for component layouts | Reusable components using viewport breakpoints for internal layout | 💡 Suggestion |

### Animation & Motion (STY-040 → STY-050)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| STY-040 | `prefers-reduced-motion` handled | Animations without `motion-reduce:` or `@media (prefers-reduced-motion)` | ⚠️ Warning |
| STY-041 | Transition duration consistent | Mix of many different durations without pattern | 💡 Suggestion |
| STY-042 | Easing consistent | Mix of `ease-in`, `ease-out`, `ease-in-out` without pattern | 💡 Suggestion |
| STY-043 | No layout-triggering animations | Animating `width`, `height`, `top`, `left` (use `transform`/`opacity`) | ⚠️ Warning |
| STY-044 | CSS animations in CSS files only | `@keyframes` defined inline or in config when they should be in CSS | 💡 Suggestion |
| STY-045 | `will-change` used sparingly | Excessive `will-change-*` on many elements | ⚠️ Warning |
| STY-046 | Loading states have animation | Skeleton/loading components without pulse or shimmer | 💡 Suggestion |
| STY-047 | Hover transitions present | Interactive elements without transition on hover state change | 💡 Suggestion |
| STY-048 | No infinite animations without purpose | `animate-*` with `infinite` on non-loading elements | ⚠️ Warning |
| STY-049 | Transition property specificity | `transition-all` overused when specific property suffices | 💡 Suggestion |
| STY-050 | Animation composition | Multiple transforms not composable (use individual `scale-*`, `rotate-*`, `translate-*`) | 💡 Suggestion |

---

## Procedure

### Step 1: Detect Setup

1. Detect Tailwind version (v3 config file vs v4 `@theme`/`@import "tailwindcss"`)
2. Read config/theme for: dark mode strategy, custom colors, spacing, fonts, plugins
3. Check for CSS preprocessors (PostCSS config)
4. Detect component library (PrimeNG, shadcn, etc.) — their internal styles are exempt

### Step 2: Collect All Style Data

Scan all template files and extract:

```
1. All Tailwind classes used (grouped by category)
2. All CSS files and their contents
3. All inline styles
4. All color values (Tailwind tokens + arbitrary)
5. All spacing values used
6. All font sizes / weights used
7. All border-radius values used
8. All shadow values used
9. All transition/animation classes
10. All dark: variants
11. All responsive variants (sm:, md:, lg:, xl:)
12. All container query variants (@sm:, @md:, @lg:)
13. All motion-reduce: variants
14. All group-*/peer-* variants
```

### Step 3: Run Checks in Parallel

Launch 3 agents:

**Agent 1 — Tailwind Compliance** (TW-001 → TW-106):
- Utility-first compliance
- Config/theme validation
- Arbitrary values audit
- Class conflicts/duplicates
- Container query patterns
- Performance patterns

**Agent 2 — Dark Mode** (DM-001 → DM-063):
- Config present and correct
- Color pairing completeness
- Common pitfalls (FOUC, images, forms)
- Semantic colors

**Agent 3 — Design System** (STY-001 → STY-050):
- Visual hierarchy consistency
- Spacing system adherence
- Animation & motion patterns
- Container query opportunities

### Step 4: Responsive Analysis (inline)

Check responsive design patterns:
- Mobile-first approach (base → `sm:` → `md:` → `lg:`)
- Key breakpoints covered
- Container queries used for reusable components
- Touch targets on mobile (44px min)
- Grid responsive variants
- Text scaling

### Step 5: Generate Grouped Report

---

## Output Format

```markdown
# 🎨 Style Audit — {Project Name}

**Framework**: {detected}
**Tailwind**: v{version} | Config: {config.js | @theme | both} | Dark mode: {class|media|selector|none}
**Plugins**: {list}
**Files scanned**: {N} templates, {N} CSS files
**Date**: {YYYY-MM-DD}

---

## Summary

| Area | ❌ | ⚠️ | 💡 | Status |
|------|---|---|---|--------|
| Tailwind Compliance | {n} | {n} | {n} | ✅/⚠️/❌ |
| Dark Mode | {n} | {n} | {n} | ✅/⚠️/❌ |
| Responsive | {n} | {n} | {n} | ✅/⚠️/❌ |
| Container Queries | {n} | {n} | {n} | ✅/⚠️/❌ |
| Design System | {n} | {n} | {n} | ✅/⚠️/❌ |
| Animation & Motion | {n} | {n} | {n} | ✅/⚠️/❌ |
| **Total** | **{n}** | **{n}** | **{n}** | |

---

## Tailwind Compliance

### Critical ❌
- [ ] **TW-007** `src/styles/card.css:5` — CSS layout rules → move to Tailwind utilities
- [ ] **TW-009** `src/components/Hero.tsx:12` — `style="margin-top: 20px"` → `mt-5`

### Warnings ⚠️
- [ ] **TW-061** `src/components/Badge.tsx:8` — `bg-[#22c55e]` → `bg-green-500`

---

## Dark Mode

### Critical ❌
- [ ] **DM-020** `src/components/Card.tsx:5` — `bg-white` → add `dark:bg-gray-950`

---

## Responsive & Container Queries

### Warnings ⚠️
- [ ] **TW-043** `src/components/Grid.tsx:3` — `grid-cols-3` without responsive variants

### Suggestions 💡
- [ ] **TW-050** `src/components/ProductCard.tsx` — reusable card should use `@container` queries

---

## Design System Consistency

### Color Palette
**Found {N} color families**: blue, green, red, gray
- [ ] ⚠️ **STY-006** Mixing `gray-*` and `slate-*` — pick one

### Spacing
**Most used**: p-4, p-6, gap-4, gap-6
- [ ] ⚠️ **STY-020** 3 instances of arbitrary spacing

### Typography
**Sizes used**: text-sm, text-base, text-lg, text-xl, text-2xl
- [ ] ✅ Font size scale is consistent

### Borders & Shadows
**Radius**: rounded-lg (dominant)
- [ ] ✅ Border radius is consistent

---

## Animation & Motion

- [ ] ⚠️ **STY-040** 5 animations without `motion-reduce:` variant
- [ ] 💡 **STY-049** 3 elements with `transition-all` → use specific property

---

## Design System Summary

| Token | Dominant | Variations | Consistent? |
|-------|----------|-----------|-------------|
| Colors | blue-600, gray-* | 4 families | ✅ |
| Spacing | 4, 6, 8 scale | 2 arbitrary | ⚠️ |
| Radius | rounded-lg | rounded-md secondary | ✅ |
| Shadows | shadow-md | shadow-sm, shadow-lg | ✅ |
| Transitions | duration-200 | duration-300 | ✅ |
| Font sizes | 5 sizes | — | ✅ |

---

## Quick Fixes

> Run `/autofix --category styles` to auto-fix safe violations.

1. ❌ Add dark mode pairs ({count} missing)
2. ⚠️ Replace arbitrary colors with tokens ({count})
3. ⚠️ Add `motion-reduce:` to animations ({count})
4. ⚠️ Replace arbitrary spacing with tokens ({count})
5. 💡 Convert reusable component breakpoints to container queries ({count})
```

---

## Notes

- **Component library styles are exempt**: PrimeNG, shadcn, Material handle their own styling
- **Design system consistency**: STY-* checks look for patterns across the project, not absolute rules
- **Dark mode is optional**: If config says no dark mode and user confirms, skip DM-* checks
- **Responsive context matters**: Not every element needs responsive variants
- **Container queries**: Suggest for reusable components, not page-level layouts
- **Animation checks**: `animate-spin` on a spinner is fine; `animate-bounce` on a paragraph is not
- **Brand colors**: Exempt from consistency checks if defined in theme config
- **v3 vs v4**: Adjust checks based on detected version
