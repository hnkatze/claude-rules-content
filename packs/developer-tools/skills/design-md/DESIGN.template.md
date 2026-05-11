# DESIGN.md — {{PROJECT_NAME}}

> **Purpose:** This document is the single source of truth for the visual language of this project. Any agent (human or AI) generating UI MUST read this file first and respect its tokens, rules, and guardrails. No arbitrary colors, no arbitrary spacing, no off-scale typography.
>
> **Companion files:** `AGENTS.md` (how to build) · `CLAUDE.md` (engineering rules) · `tailwind.css` / `@theme {}` block (runtime tokens).

---

## 1. Metadata

| Field | Value |
|-------|-------|
| Project | {{PROJECT_NAME}} |
| Version | {{VERSION}} (semver) |
| Last updated | {{YYYY-MM-DD}} |
| Owner | {{NAME / TEAM}} |
| Stack | {{Angular 20 / Next 15 / Astro 5}} · Tailwind v4 · TypeScript strict |
| Theme modes | Light · Dark (dual-token strategy) |
| Target platforms | {{web · mobile-web · native-web}} |

---

## 2. Brand Identity

### 2.1 Mood & Voice

- **Tone:** {{e.g. confident, minimal, editorial / playful, energetic, bold / technical, precise, trustworthy}}
- **Inspiration:** {{e.g. Linear's precision, Stripe's documentation warmth, Vercel's density}}
- **Anti-inspiration (what we are NOT):** {{e.g. no dribbble-style gradients, no generic SaaS blue, no skeuomorphism, no glassmorphism overuse}}

### 2.2 Design Principles

1. **{{PRINCIPLE_1}}** — {{one-line rationale, e.g. "Clarity over cleverness: every element must justify its existence"}}
2. **{{PRINCIPLE_2}}** — {{...}}
3. **{{PRINCIPLE_3}}** — {{...}}
4. **{{PRINCIPLE_4}}** — {{...}}

### 2.3 Visual Anti-Patterns (never do)

- ❌ Arbitrary hex colors outside the palette below
- ❌ Font sizes outside the typography scale
- ❌ Padding/margin outside the 4px spacing scale
- ❌ Border radius outside the defined set
- ❌ Shadows outside the elevation system
- ❌ Generic AI-looking gradients (purple→pink, blue→teal diagonal)
- ❌ `transition-all` when a specific property suffices
- ❌ Icon-only buttons without `aria-label`

---

## 3. Color System

All colors use **oklch** for perceptual uniformity and P3 wide-gamut support. Every color has a semantic role; raw hex values are forbidden in components.

### 3.1 Primitive Palette (scales)

Each scale is 50 → 950 using oklch. Tokens are defined in `@theme {}` and consumed via Tailwind utilities (`bg-brand-500`, `text-neutral-700`, etc.).

```css
@theme {
  /* Brand */
  --color-brand-50:  oklch(0.97 0.02 {{hue}});
  --color-brand-100: oklch(0.93 0.04 {{hue}});
  --color-brand-200: oklch(0.86 0.08 {{hue}});
  --color-brand-300: oklch(0.78 0.12 {{hue}});
  --color-brand-400: oklch(0.70 0.16 {{hue}});
  --color-brand-500: oklch(0.62 0.20 {{hue}}); /* PRIMARY */
  --color-brand-600: oklch(0.54 0.20 {{hue}});
  --color-brand-700: oklch(0.46 0.18 {{hue}});
  --color-brand-800: oklch(0.38 0.14 {{hue}});
  --color-brand-900: oklch(0.28 0.10 {{hue}});
  --color-brand-950: oklch(0.18 0.06 {{hue}});

  /* Neutral (warm/cool/true — pick one) */
  --color-neutral-50:  oklch(0.98 0.00 0);
  --color-neutral-100: oklch(0.95 0.00 0);
  --color-neutral-200: oklch(0.90 0.00 0);
  --color-neutral-300: oklch(0.82 0.00 0);
  --color-neutral-400: oklch(0.68 0.00 0);
  --color-neutral-500: oklch(0.54 0.00 0);
  --color-neutral-600: oklch(0.42 0.00 0);
  --color-neutral-700: oklch(0.32 0.00 0);
  --color-neutral-800: oklch(0.22 0.00 0);
  --color-neutral-900: oklch(0.14 0.00 0);
  --color-neutral-950: oklch(0.08 0.00 0);

  /* Status */
  --color-success-500: oklch(0.65 0.18 145);
  --color-warning-500: oklch(0.78 0.17 75);
  --color-danger-500:  oklch(0.60 0.22 25);
  --color-info-500:    oklch(0.66 0.15 230);
}
```

### 3.2 Semantic Tokens (light ↔ dark pairs)

Components MUST use semantic tokens, not primitives. Each semantic token has a light and dark value bound via `dark:` variants or CSS custom properties.

| Token | Role | Light | Dark |
|-------|------|-------|------|
| `--surface-base` | App background | `neutral-50` | `neutral-950` |
| `--surface-raised` | Cards, panels | `white` | `neutral-900` |
| `--surface-overlay` | Modals, popovers | `white` | `neutral-800` |
| `--surface-sunken` | Input backgrounds | `neutral-100` | `neutral-900` |
| `--border-subtle` | Dividers, hairlines | `neutral-200` | `neutral-800` |
| `--border-default` | Input borders | `neutral-300` | `neutral-700` |
| `--border-strong` | Focus, emphasis | `neutral-400` | `neutral-600` |
| `--text-primary` | Body, headings | `neutral-900` | `neutral-50` |
| `--text-secondary` | Captions, meta | `neutral-600` | `neutral-400` |
| `--text-tertiary` | Placeholders | `neutral-500` | `neutral-500` |
| `--text-inverse` | On brand surfaces | `white` | `neutral-950` |
| `--accent-primary` | Primary actions | `brand-600` | `brand-400` |
| `--accent-hover` | Primary hover | `brand-700` | `brand-300` |
| `--accent-muted` | Subtle brand | `brand-100` | `brand-900` |

### 3.3 Contrast Contract (non-negotiable)

- Body text vs. surface: **≥ 4.5:1** (WCAG AA)
- Large text (≥18pt / 14pt bold): **≥ 3:1**
- Interactive elements vs. adjacent surface: **≥ 3:1**
- Focus ring vs. any background: **≥ 3:1**

Any token pair that fails these ratios is a bug — not a design choice.

### 3.4 Forbidden Color Uses

- Color as the **only** signal for state (always pair with icon/text)
- Pure black (`#000`) on pure white (`#fff`) — use `neutral-900` / `neutral-50`
- Red for non-destructive actions
- Green for non-successful states
- Saturated colors > 20% area of any viewport

---

## 4. Typography

### 4.1 Font Stack

| Role | Family | Fallback | Weight range |
|------|--------|----------|--------------|
| Sans (UI) | {{Inter / Geist / system-ui}} | `ui-sans-serif, system-ui, sans-serif` | 400 · 500 · 600 · 700 |
| Serif (editorial) | {{optional — e.g. Source Serif 4}} | `ui-serif, Georgia, serif` | 400 · 600 |
| Mono (code) | {{JetBrains Mono / Geist Mono}} | `ui-monospace, SFMono-Regular, monospace` | 400 · 600 |
| Display (marketing only) | {{optional}} | — | 700 |

### 4.2 Type Scale (fluid, clamp-based)

Prefer `clamp()` over fixed sizes for responsive typography. Scale ratio: **1.250 (major third)**.

| Token | Size (min → max) | Line-height | Tracking | Use |
|-------|------------------|-------------|----------|-----|
| `text-xs` | `0.75rem` | 1.5 | 0.02em | Captions, labels, badges |
| `text-sm` | `0.875rem` | 1.5 | 0 | Secondary UI, table body |
| `text-base` | `1rem` | 1.6 | 0 | Body copy |
| `text-lg` | `1.125rem` | 1.5 | 0 | Subhead |
| `text-xl` | `clamp(1.25rem, 2vw, 1.5rem)` | 1.4 | -0.01em | H4 |
| `text-2xl` | `clamp(1.5rem, 3vw, 1.875rem)` | 1.3 | -0.015em | H3 |
| `text-3xl` | `clamp(1.875rem, 4vw, 2.5rem)` | 1.2 | -0.02em | H2 |
| `text-4xl` | `clamp(2.5rem, 6vw, 3.75rem)` | 1.1 | -0.025em | H1 |
| `text-display` | `clamp(3rem, 8vw, 6rem)` | 1.0 | -0.03em | Hero only |

### 4.3 Rules

- **Line length:** 45–75 characters for body copy (`max-w-prose` or `max-w-[65ch]`)
- **Heading hierarchy:** never skip levels (`h1 → h2 → h3`)
- **All-caps:** only for labels ≤ `text-xs`, with `tracking-wider`
- **Numbers:** prefer `font-variant-numeric: tabular-nums` in tables
- **No italic** for UI labels or buttons (reserve for editorial)
- **Weights:** max 3 per view — default 400, emphasis 500, strong 600/700

---

## 5. Spacing & Layout

### 5.1 Spacing Scale (4px base)

Only these values exist. Any `p-[13px]` is a bug.

`0 · 0.5 · 1 · 1.5 · 2 · 3 · 4 · 5 · 6 · 8 · 10 · 12 · 16 · 20 · 24 · 32 · 40 · 48 · 56 · 64`

(`0.5 = 2px`, `1 = 4px`, `4 = 16px`, `8 = 32px`, `16 = 64px`, etc.)

### 5.2 Density Rules

| Context | Default gap | Default padding |
|---------|-------------|-----------------|
| Card | — | `p-6` |
| List item | `gap-3` | `py-3 px-4` |
| Form field | `gap-1.5` (label↔input) | `py-2 px-3` |
| Button | — | `py-2 px-4` (md) |
| Page gutter | — | `px-4 sm:px-6 lg:px-8` |
| Section vertical | `space-y-8` | `py-12 lg:py-20` |

### 5.3 Container Widths

| Token | Max width | Use |
|-------|-----------|-----|
| `container-sm` | `640px` | Narrow reading |
| `container-md` | `768px` | Forms, focused flows |
| `container-lg` | `1024px` | Dashboards |
| `container-xl` | `1280px` | Marketing |
| `container-prose` | `65ch` | Long-form content |

### 5.4 Radius Scale

`0 · 2px · 4px · 6px · 8px · 12px · 16px · 24px · 9999px`

| Token | Value | Use |
|-------|-------|-----|
| `rounded-none` | 0 | Tables, full-bleed |
| `rounded-sm` | 2px | Tags, chips |
| `rounded` | 4px | Default inputs |
| `rounded-md` | 6px | Buttons (compact) |
| `rounded-lg` | 8px | Buttons (default), cards |
| `rounded-xl` | 12px | Cards (emphasis) |
| `rounded-2xl` | 16px | Modals, overlays |
| `rounded-3xl` | 24px | Hero panels |
| `rounded-full` | 9999px | Avatars, pills |

---

## 6. Depth & Elevation

Shadows convey hierarchy, not decoration. Every shadow has a semantic role.

| Token | Value | Use |
|-------|-------|-----|
| `shadow-none` | — | Default, flat |
| `shadow-xs` | `0 1px 2px oklch(0 0 0 / 0.04)` | Subtle separation |
| `shadow-sm` | `0 1px 3px oklch(0 0 0 / 0.08)` | Cards at rest |
| `shadow-md` | `0 4px 12px oklch(0 0 0 / 0.10)` | Cards on hover |
| `shadow-lg` | `0 12px 32px oklch(0 0 0 / 0.12)` | Popovers, dropdowns |
| `shadow-xl` | `0 24px 64px oklch(0 0 0 / 0.16)` | Modals |
| `shadow-inner` | `inset 0 1px 2px oklch(0 0 0 / 0.06)` | Input depth |

**Dark mode:** shadows use `oklch(0 0 0 / 0.4+)` with longer blur — light-on-dark needs heavier shadow.

---

## 7. Motion

### 7.1 Durations

| Token | Value | Use |
|-------|-------|-----|
| `duration-75` | 75ms | Color state changes |
| `duration-150` | 150ms | Default transitions |
| `duration-200` | 200ms | Hover, focus |
| `duration-300` | 300ms | Component mount |
| `duration-500` | 500ms | Page transitions |
| `duration-700` | 700ms | Hero entrances |

### 7.2 Easing

| Token | Curve | Use |
|-------|-------|-----|
| `ease-linear` | `linear` | Progress bars only |
| `ease-out` | `cubic-bezier(0.16, 1, 0.3, 1)` | Entering elements (DEFAULT) |
| `ease-in` | `cubic-bezier(0.7, 0, 0.84, 0)` | Exiting elements |
| `ease-in-out` | `cubic-bezier(0.65, 0, 0.35, 1)` | Loops, back-and-forth |
| `ease-spring` | custom `linear()` | Emphasized UI feedback |

### 7.3 Motion Rules

- **Default transition:** `transition-colors duration-150 ease-out`
- **Never `transition-all`** — specify the property
- **Always respect `motion-reduce:`** — disable or reduce any non-essential motion
- **Entrance:** fade + small translate (≤ 8px), never from outside viewport
- **Exit:** fade only (translate causes layout shift perception)
- **Loading:** `animate-pulse` for skeletons, `animate-spin` for spinners, never both

---

## 8. Components

Each component spec is the **contract**. Agents must match these shapes exactly.

### 8.1 Button

**Variants:** `primary · secondary · ghost · danger · link`
**Sizes:** `sm · md (default) · lg`
**States:** `default · hover · active · focus-visible · disabled · loading`

```
Primary (md):
  bg: accent-primary → hover: accent-hover → active: darken 10%
  text: text-inverse
  padding: py-2 px-4
  radius: rounded-lg
  font: text-sm font-semibold
  transition: transition-colors duration-150 ease-out
  focus: ring-2 ring-offset-2 ring-accent-primary
  disabled: opacity-50 cursor-not-allowed
  loading: spinner replaces text, width locked
```

Required: always has accessible name (text or `aria-label` for icon-only).

### 8.2 Input

**Variants:** `text · email · password · number · search · textarea`
**States:** `default · focus · error · disabled · readonly`

```
Default:
  bg: surface-sunken
  border: 1px border-default
  text: text-primary
  placeholder: text-tertiary
  padding: py-2 px-3
  radius: rounded
  font: text-sm
  height: h-10 (md)

Focus:
  border: border-strong (or accent-primary)
  ring: ring-2 ring-accent-primary/20
  outline: none

Error:
  border: danger-500
  ring: ring-danger-500/20
  + error message below (text-xs text-danger-500 role="alert")
```

Always has associated `<label>` (or `aria-label`). Error messages reference input via `aria-describedby`.

### 8.3 Card

**Variants:** `flat · raised · interactive`

```
Flat:
  bg: surface-raised
  border: 1px border-subtle
  radius: rounded-xl
  padding: p-6

Raised:
  bg: surface-raised
  shadow: shadow-sm → hover: shadow-md (if interactive)
  radius: rounded-xl
  padding: p-6

Interactive:
  + cursor-pointer
  + transition-shadow duration-200
  + hover: -translate-y-0.5 (subtle lift)
  + focus-visible: ring-2 ring-accent-primary
```

### 8.4 Navigation

**Variants:** `top-bar · side-bar · breadcrumb · tabs`

- **Top-bar:** `h-16` · `surface-raised` · `border-b border-subtle` · sticky with `backdrop-blur-md` when scrolled
- **Side-bar:** `w-64` · collapsible to `w-16` · item height `h-10` · active state uses `accent-muted` bg + `accent-primary` text
- **Breadcrumb:** `text-sm text-secondary` · separator `/` with `text-tertiary` · last item `text-primary`
- **Tabs:** underline style (`border-b-2`), active `border-accent-primary text-primary`, inactive `border-transparent text-secondary`

### 8.5 Modal / Dialog

```
Overlay: bg-neutral-950/60 backdrop-blur-sm
Container: surface-overlay · rounded-2xl · shadow-xl · max-w-lg · p-6
Entrance: fade + scale-95 → scale-100 · duration-200 ease-out
Focus: trap inside, return to trigger on close
Dismiss: Esc key · overlay click · close button (top-right)
```

### 8.6 Toast / Notification

```
Position: top-right (desktop) · top-center (mobile)
Duration: 5s default · 8s for errors · sticky for actions
Variants: info · success · warning · danger
Layout: icon (20px) + message + optional action + close (×)
Max stack: 3 visible, others queued
aria-live: polite (info/success) · assertive (warning/danger)
```

### 8.7 Form Layout

- Labels: always above inputs, `text-sm font-medium text-primary`, `mb-1.5`
- Help text: `text-xs text-secondary`, `mt-1`
- Error text: `text-xs text-danger-500`, `mt-1`, `role="alert"`
- Required indicator: `*` after label in `text-danger-500`, with `aria-required`
- Field groups: `fieldset` + `legend`, `gap-4` between fields

---

## 9. Responsive Strategy

### 9.1 Breakpoints (viewport)

| Token | Min width | Target |
|-------|-----------|--------|
| `sm:` | 640px | Large phone landscape |
| `md:` | 768px | Tablet portrait |
| `lg:` | 1024px | Tablet landscape / small desktop |
| `xl:` | 1280px | Desktop |
| `2xl:` | 1536px | Large desktop |

### 9.2 Container Queries (preferred for components)

Components that appear in different containers (sidebar vs main) MUST use `@container`:

```html
<article class="@container">
  <div class="grid grid-cols-1 @md:grid-cols-2 @lg:grid-cols-3 gap-4">
    ...
  </div>
</article>
```

### 9.3 Mobile-First Rule

Base styles target smallest screen. Use `sm: md: lg:` to scale up. **Never use `max-*:` prefixes** for layout — it reads backwards.

### 9.4 Touch Targets

Interactive elements: minimum **44×44px** hit area on touch. Use `min-h-[44px]` for buttons on mobile.

---

## 10. Accessibility Guardrails

Non-negotiable. Any violation is a ship-blocker.

- **Semantic HTML:** `<button>` for actions, `<a>` for navigation — never `<div onclick>`
- **Heading hierarchy:** sequential, never skip levels
- **Form labels:** every input has `<label for>` or `aria-label`
- **Focus visible:** every interactive element has a visible focus ring (`focus-visible:ring-2`)
- **Keyboard:** every interactive flow works without a mouse; Tab order follows DOM order
- **Escape key:** closes modals, dropdowns, popovers
- **Focus trap:** modals trap focus; return focus to trigger on close
- **ARIA:** `aria-label`, `aria-describedby`, `aria-expanded`, `aria-controls`, `role="alert"` as needed
- **Live regions:** dynamic content uses `aria-live="polite"` (or `assertive` for errors)
- **Contrast:** ≥ 4.5:1 body, ≥ 3:1 large/interactive (see §3.3)
- **Motion:** `motion-reduce:` variant disables or simplifies all non-essential animation
- **Alt text:** informative images have descriptive `alt`; decorative images have `alt=""`
- **Color independence:** never convey state by color alone (pair with icon/text)

---

## 11. Agent Prompt Guide

> This section is for AI agents generating UI from this document.

### 11.1 Read order

1. Read **§2 Brand Identity** to set tone
2. Read **§3 Color System** to lock palette
3. Read **§4 Typography** to lock scale
4. Read **§5 Spacing & Layout** to lock rhythm
5. Read **§6–§7** for depth and motion
6. Read **§8 Components** for spec-level contracts
7. Read **§9–§10** for responsive + a11y rules

### 11.2 Hard rules when generating

- ✅ Use only tokens defined here (Tailwind utilities that map to `@theme`)
- ✅ Match component specs in §8 exactly — do not invent variants
- ✅ Include all required states (hover, focus-visible, disabled, loading)
- ✅ Include dark mode (`dark:` variant) for every color
- ✅ Include `motion-reduce:` for every animation
- ❌ Never invent colors, sizes, spacings, radii outside the scales
- ❌ Never skip a11y attributes (labels, roles, aria-*)
- ❌ Never use `transition-all`, `any`, inline styles, or hex values in components

### 11.3 When the doc is silent

If this document does not define a pattern you need:
1. **Do not invent** — ask the user first
2. Propose an addition to this document
3. Once approved, update this file **before** writing the component

### 11.4 Validation hooks

This document is paired with:
- `audit-styles` — detects drift from tokens
- `audit-a11y` — validates accessibility contract
- `autofix` — corrects arbitrary values to tokens
- `frontend-design` — reads this file before generating new UI

---

## 12. Changelog

| Date | Version | Change | Author |
|------|---------|--------|--------|
| {{YYYY-MM-DD}} | 1.0.0 | Initial design system | {{AUTHOR}} |

---

**End of DESIGN.md.** If you are an agent and reached here without reading the above, restart from §1.
