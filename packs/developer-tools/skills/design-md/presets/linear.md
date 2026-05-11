# DESIGN.md — Linear Preset

> **Purpose:** This document is the single source of truth for the visual language of this project. Any agent (human or AI) generating UI MUST read this file first and respect its tokens, rules, and guardrails. No arbitrary colors, no arbitrary spacing, no off-scale typography.
>
> **Companion files:** `AGENTS.md` (how to build) · `CLAUDE.md` (engineering rules) · `tailwind.css` / `@theme {}` block (runtime tokens).

---

## 1. Metadata

| Field | Value |
|-------|-------|
| Project | Linear Preset |
| Version | 1.0.0 (semver) |
| Last updated | 2026-04-15 |
| Owner | Design System Team |
| Stack | Next 15 · Tailwind v4 · TypeScript strict |
| Theme modes | Dark (default) · Light (dual-token strategy) |
| Target platforms | web · native-web |

---

## 2. Brand Identity

### 2.1 Mood & Voice

- **Tone:** technical, precise, dense, developer-focused. Every pixel is intentional; every transition is snappy. The product should feel like a well-tuned IDE, not a consumer app.
- **Inspiration:** Linear's precision, the rhythm of a good terminal, SF Mono labels, keyboard-first muscle memory.
- **Anti-inspiration (what we are NOT):** no illustrations, no mascots, no gradient hero backgrounds, no 3D blobs, no "fun" marketing-site tropes inside the product, no soft "friendly SaaS" rounded corners.

### 2.2 Design Principles

1. **Clarity over cleverness** — every element must justify its existence; if it doesn't serve the task, remove it.
2. **Speed is a feature** — transitions ≤ 150ms; the UI must never feel like it's pondering.
3. **Dense by default** — favor information density; users are power users and trust us to pack screens.
4. **Keyboard-first** — every action reachable via shortcut; discoverability through a command menu, not through visual affordances.

### 2.3 Visual Anti-Patterns (never do)

- ❌ Arbitrary hex colors outside the palette below
- ❌ Font sizes outside the typography scale
- ❌ Padding/margin outside the 4px spacing scale
- ❌ Border radius outside the defined set
- ❌ Shadows outside the elevation system
- ❌ Generic AI-looking gradients (purple→pink, blue→teal diagonal)
- ❌ `transition-all` when a specific property suffices
- ❌ Icon-only buttons without `aria-label`
- ❌ Decorative illustrations, stock photos, or 3D renders in product surfaces
- ❌ Marketing-style hero gradients inside authenticated product screens

---

## 3. Color System

All colors use **oklch** for perceptual uniformity and P3 wide-gamut support. Every color has a semantic role; raw hex values are forbidden in components.

### 3.1 Primitive Palette (scales)

Each scale is 50 → 950 using oklch. Tokens are defined in `@theme {}` and consumed via Tailwind utilities (`bg-brand-500`, `text-neutral-700`, etc.).

```css
@theme {
  /* Brand — iconic Linear magenta/pink-purple (hue 318) */
  --color-brand-50:  oklch(0.97 0.02 318);
  --color-brand-100: oklch(0.93 0.05 318);
  --color-brand-200: oklch(0.86 0.09 318);
  --color-brand-300: oklch(0.78 0.14 318);
  --color-brand-400: oklch(0.70 0.18 318);
  --color-brand-500: oklch(0.62 0.21 318); /* PRIMARY — magenta */
  --color-brand-600: oklch(0.54 0.21 318);
  --color-brand-700: oklch(0.46 0.19 318);
  --color-brand-800: oklch(0.38 0.15 318);
  --color-brand-900: oklch(0.28 0.11 318);
  --color-brand-950: oklch(0.18 0.07 318);

  /* Neutral — cool/blue-tinted (hue 250, low chroma) */
  --color-neutral-50:  oklch(0.985 0.003 250);
  --color-neutral-100: oklch(0.96  0.004 250);
  --color-neutral-200: oklch(0.91  0.006 250);
  --color-neutral-300: oklch(0.83  0.008 250);
  --color-neutral-400: oklch(0.68  0.010 250);
  --color-neutral-500: oklch(0.54  0.012 250);
  --color-neutral-600: oklch(0.42  0.012 250);
  --color-neutral-700: oklch(0.32  0.010 250);
  --color-neutral-800: oklch(0.22  0.008 250);
  --color-neutral-900: oklch(0.15  0.006 250);
  --color-neutral-950: oklch(0.09  0.004 250);

  /* Status — cool palette, slightly desaturated to fit the system */
  --color-success-500: oklch(0.68 0.16 150);
  --color-warning-500: oklch(0.78 0.16 75);
  --color-danger-500:  oklch(0.60 0.22 25);
  --color-info-500:    oklch(0.66 0.15 240);
}
```

### 3.2 Semantic Tokens (light ↔ dark pairs)

Components MUST use semantic tokens, not primitives. Each semantic token has a light and dark value bound via `dark:` variants or CSS custom properties. Dark is the canonical mode — design there first.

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

- Body text vs. surface: **≥ 4.5:1** (WCAG AA) — verified pairs: `neutral-900`/`neutral-50` ≈ 17.8:1 · `neutral-50`/`neutral-950` ≈ 18.6:1
- Large text (≥18pt / 14pt bold): **≥ 3:1**
- Interactive elements vs. adjacent surface: **≥ 3:1** — `brand-600` on `neutral-50` ≈ 4.9:1 · `brand-400` on `neutral-950` ≈ 6.1:1
- Focus ring vs. any background: **≥ 3:1**

Any token pair that fails these ratios is a bug — not a design choice.

### 3.4 Forbidden Color Uses

- Color as the **only** signal for state (always pair with icon/text)
- Pure black (`#000`) on pure white (`#fff`) — use `neutral-900` / `neutral-50`
- Red for non-destructive actions
- Green for non-successful states
- Saturated colors > 20% area of any viewport
- Brand magenta used for more than one element per screen region (it's a punctuation color, not a fill)

---

## 4. Typography

### 4.1 Font Stack

| Role | Family | Fallback | Weight range |
|------|--------|----------|--------------|
| Sans (UI) | Inter Display, Inter | `ui-sans-serif, system-ui, sans-serif` | 400 · 500 · 600 · 700 |
| Serif (editorial) | — (unused) | `ui-serif, Georgia, serif` | — |
| Mono (code) | JetBrains Mono | `ui-monospace, SFMono-Regular, monospace` | 400 · 600 |
| Display (marketing only) | Inter Display | — | 600 · 700 |

### 4.2 Type Scale (fluid, clamp-based)

Prefer `clamp()` over fixed sizes for responsive typography. Scale ratio: **1.200 (minor third — tight)**. Tracking is aggressive: headings lose letter-space, body stays at 0.

| Token | Size (min → max) | Line-height | Tracking | Use |
|-------|------------------|-------------|----------|-----|
| `text-xs` | `0.75rem` | 1.45 | 0 | Captions, labels, badges, keyboard hints |
| `text-sm` | `0.8125rem` | 1.45 | 0 | Secondary UI, table body, most product text |
| `text-base` | `0.9375rem` | 1.5 | 0 | Body copy (denser than typical) |
| `text-lg` | `1.0625rem` | 1.4 | -0.01em | Subhead |
| `text-xl` | `clamp(1.1875rem, 1.6vw, 1.375rem)` | 1.35 | -0.015em | H4 |
| `text-2xl` | `clamp(1.4375rem, 2.4vw, 1.75rem)` | 1.25 | -0.02em | H3 |
| `text-3xl` | `clamp(1.75rem, 3.2vw, 2.25rem)` | 1.15 | -0.02em | H2 |
| `text-4xl` | `clamp(2.25rem, 5vw, 3.25rem)` | 1.05 | -0.025em | H1 |
| `text-display` | `clamp(2.75rem, 7vw, 5rem)` | 1.0 | -0.03em | Marketing hero only |

### 4.3 Rules

- **Line length:** 60–75 characters for body copy (`max-w-[68ch]`) — denser than prose-oriented products
- **Heading hierarchy:** never skip levels (`h1 → h2 → h3`)
- **All-caps:** only for labels ≤ `text-xs`, with `tracking-wider` (used sparingly for section eyebrows)
- **Numbers:** `font-variant-numeric: tabular-nums` in tables, counters, metrics, and any list of issues
- **No italic** for UI labels or buttons (reserve for citation/emphasis in docs only)
- **Weights:** max 3 per view — default 450 (Inter's optical weight), emphasis 500, strong 600

---

## 5. Spacing & Layout

### 5.1 Spacing Scale (4px base)

Only these values exist. Any `p-[13px]` is a bug.

`0 · 0.5 · 1 · 1.5 · 2 · 3 · 4 · 5 · 6 · 8 · 10 · 12 · 16 · 20 · 24 · 32 · 40 · 48 · 56 · 64`

(`0.5 = 2px`, `1 = 4px`, `4 = 16px`, `8 = 32px`, `16 = 64px`, etc.)

### 5.2 Density Rules

Linear is denser than generic SaaS — prefer the tighter padding.

| Context | Default gap | Default padding |
|---------|-------------|-----------------|
| Card | — | `p-4` |
| List item | `gap-2` | `py-2 px-3` |
| Form field | `gap-1` (label↔input) | `py-1.5 px-2.5` |
| Button | — | `py-1.5 px-3` (md) |
| Page gutter | — | `px-4 sm:px-6 lg:px-8` |
| Section vertical | `space-y-6` | `py-8 lg:py-12` |
| Sidebar item | `gap-2` | `py-1.5 px-2` |

### 5.3 Container Widths

| Token | Max width | Use |
|-------|-----------|-----|
| `container-sm` | `640px` | Narrow reading |
| `container-md` | `768px` | Forms, focused flows |
| `container-lg` | `1024px` | Dashboards |
| `container-xl` | `1280px` | Marketing |
| `container-2xl` | `1440px` | Data-heavy product views |
| `container-prose` | `68ch` | Docs and changelog |

### 5.4 Radius Scale

Linear favors **small, sharp** radii. `rounded-xl` and above are for marketing only.

`0 · 2px · 4px · 6px · 8px · 12px · 9999px`

| Token | Value | Use |
|-------|-------|-----|
| `rounded-none` | 0 | Tables, full-bleed, dividers |
| `rounded-sm` | 2px | Tags, chips, keyboard hints |
| `rounded` | 4px | Default inputs, small buttons |
| `rounded-md` | 6px | Buttons (default), cards |
| `rounded-lg` | 8px | Cards (emphasis), dropdowns |
| `rounded-xl` | 12px | Modals, marketing only |
| `rounded-full` | 9999px | Avatars, status dots |

---

## 6. Depth & Elevation

Shadows convey hierarchy, not decoration. Linear uses shadows sparingly — the UI is mostly flat with borders as the primary separator.

| Token | Value | Use |
|-------|-------|-----|
| `shadow-none` | — | Default, flat (90% of surfaces) |
| `shadow-xs` | `0 1px 2px oklch(0 0 0 / 0.06)` | Subtle separation |
| `shadow-sm` | `0 1px 2px oklch(0 0 0 / 0.08), 0 1px 1px oklch(0 0 0 / 0.04)` | Popovers at rest |
| `shadow-md` | `0 4px 8px oklch(0 0 0 / 0.08), 0 2px 4px oklch(0 0 0 / 0.04)` | Hover on interactive cards |
| `shadow-lg` | `0 8px 24px oklch(0 0 0 / 0.10), 0 4px 8px oklch(0 0 0 / 0.06)` | Dropdowns, command menu |
| `shadow-xl` | `0 16px 40px oklch(0 0 0 / 0.14), 0 8px 16px oklch(0 0 0 / 0.08)` | Modals |
| `shadow-inner` | `inset 0 1px 1px oklch(0 0 0 / 0.05)` | Input depth (rarely used) |

**Dark mode:** shadows use `oklch(0 0 0 / 0.5+)` with longer blur, paired with a 1px `neutral-800` border. Light-on-dark needs the border to read at all.

---

## 7. Motion

### 7.1 Durations

Linear is fast. Anything over 200ms feels sluggish in-product.

| Token | Value | Use |
|-------|-------|-----|
| `duration-75` | 75ms | Color state changes, hover |
| `duration-100` | 100ms | Buttons, links |
| `duration-150` | 150ms | Default transitions, component state |
| `duration-200` | 200ms | Component mount, dropdowns |
| `duration-300` | 300ms | Modal entrance (reserved) |
| `duration-500` | 500ms | Marketing page transitions only |

### 7.2 Easing

| Token | Curve | Use |
|-------|-------|-----|
| `ease-linear` | `linear` | Progress bars only |
| `ease-out` | `cubic-bezier(0.16, 1, 0.3, 1)` | Entering elements (DEFAULT) |
| `ease-in` | `cubic-bezier(0.7, 0, 0.84, 0)` | Exiting elements |
| `ease-in-out` | `cubic-bezier(0.65, 0, 0.35, 1)` | Loops, back-and-forth |
| `ease-snap` | `cubic-bezier(0.2, 0.8, 0.2, 1)` | Linear-signature crisp snap |

### 7.3 Motion Rules

- **Default transition:** `transition-colors duration-100 ease-out`
- **Never `transition-all`** — specify the property (`transition-colors`, `transition-transform`, `transition-opacity`)
- **Always respect `motion-reduce:`** — disable or reduce any non-essential motion
- **Entrance:** fade + translate-y-1 (4px) max, never from outside viewport
- **Exit:** fade only (translate causes layout shift perception)
- **Loading:** `animate-pulse` for skeletons, `animate-spin` for spinners, never both
- **No bounce** — Linear never overshoots; springs use damped curves only

---

## 8. Components

Each component spec is the **contract**. Agents must match these shapes exactly.

### 8.1 Button

**Variants:** `primary · secondary · ghost · danger · link`
**Sizes:** `xs · sm · md (default) · lg`
**States:** `default · hover · active · focus-visible · disabled · loading`

```
Primary (md):
  bg: accent-primary → hover: accent-hover → active: brand-800
  text: text-inverse
  padding: py-1.5 px-3
  radius: rounded-md (6px)
  font: text-sm font-medium (500)
  border: 1px transparent (reserved for dark mode subtle ring)
  height: h-8
  transition: transition-colors duration-100 ease-out
  focus: ring-2 ring-offset-1 ring-accent-primary/60 ring-offset-surface-base
  disabled: opacity-50 cursor-not-allowed
  loading: spinner replaces text, width locked

Secondary (md):
  bg: surface-raised → hover: surface-sunken
  text: text-primary
  border: 1px border-default → hover: border-strong
  rest: same dimensions as primary

Ghost (md):
  bg: transparent → hover: surface-sunken
  text: text-secondary → hover: text-primary

Sizes:
  xs: h-6  py-0.5 px-2  text-xs
  sm: h-7  py-1   px-2.5 text-xs
  md: h-8  py-1.5 px-3   text-sm
  lg: h-10 py-2   px-4   text-sm
```

Required: always has accessible name (text or `aria-label` for icon-only). Keyboard shortcut hint (if any) rendered as `<kbd>` with `text-xs text-tertiary` inside the button.

### 8.2 Input

**Variants:** `text · email · password · number · search · textarea`
**States:** `default · focus · error · disabled · readonly`

```
Default:
  bg: surface-sunken
  border: 1px border-default
  text: text-primary
  placeholder: text-tertiary
  padding: py-1.5 px-2.5
  radius: rounded (4px)
  font: text-sm
  height: h-8 (md)

Focus:
  border: accent-primary
  ring: ring-2 ring-accent-primary/25
  outline: none

Error:
  border: danger-500
  ring: ring-2 ring-danger-500/25
  + error message below (text-xs text-danger-500 role="alert")
```

Always has associated `<label>` (or `aria-label`). Error messages reference input via `aria-describedby`.

### 8.3 Card

**Variants:** `flat · raised · interactive`

```
Flat (default — Linear's preferred):
  bg: surface-raised
  border: 1px border-subtle
  radius: rounded-md (6px)
  padding: p-4
  shadow: none

Raised:
  bg: surface-raised
  border: 1px border-subtle
  shadow: shadow-xs
  radius: rounded-md
  padding: p-4

Interactive:
  + cursor-pointer
  + transition-colors duration-100
  + hover: border-default (one step stronger)
  + focus-visible: ring-2 ring-accent-primary/60 ring-offset-1
  (no translate — Linear does not lift cards)
```

### 8.4 Navigation

**Variants:** `top-bar · side-bar · breadcrumb · tabs · command-menu`

- **Top-bar:** `h-12` · `surface-base` · `border-b border-subtle` · no backdrop-blur (it's always opaque)
- **Side-bar:** `w-60` · collapsible to `w-12` (icon-only) · item height `h-7` · active state uses `surface-sunken` bg + `text-primary` + `border-l-2 border-accent-primary` (2px left indicator)
- **Breadcrumb:** `text-sm text-secondary` · separator `/` with `text-tertiary` · last item `text-primary`
- **Tabs:** underline style (`border-b-2`), active `border-accent-primary text-primary`, inactive `border-transparent text-secondary hover:text-primary`
- **Command menu:** centered modal, `w-[min(640px,90vw)]`, `rounded-lg`, `shadow-lg`, input at top with keyboard hints, results list below

### 8.5 Modal / Dialog

```
Overlay: bg-neutral-950/70 (no blur — keep UI crisp)
Container: surface-overlay · border 1px border-subtle · rounded-lg · shadow-xl · max-w-md · p-5
Entrance: fade + translate-y-1 → 0 · duration-150 ease-out
Focus: trap inside, return to trigger on close
Dismiss: Esc key · overlay click · close button (top-right, ghost)
```

### 8.6 Toast / Notification

```
Position: bottom-right (desktop) · bottom-center (mobile)
Duration: 4s default · 6s for errors · sticky for actions
Variants: info · success · warning · danger
Layout: status icon (16px) + message + optional action (link style) + close (×)
Width: w-80, max-w-[calc(100vw-2rem)]
Max stack: 3 visible, others queued
aria-live: polite (info/success) · assertive (warning/danger)
```

### 8.7 Form Layout

- Labels: always above inputs, `text-xs font-medium text-secondary`, `mb-1`
- Help text: `text-xs text-tertiary`, `mt-1`
- Error text: `text-xs text-danger-500`, `mt-1`, `role="alert"`
- Required indicator: `*` after label in `text-danger-500`, with `aria-required`
- Field groups: `fieldset` + `legend`, `gap-3` between fields (tight)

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
  <div class="grid grid-cols-1 @md:grid-cols-2 @lg:grid-cols-3 gap-3">
    ...
  </div>
</article>
```

### 9.3 Mobile-First Rule

Base styles target smallest screen. Use `sm: md: lg:` to scale up. **Never use `max-*:` prefixes** for layout — it reads backwards. Linear's product is desktop-first in practice, but the CSS remains mobile-first.

### 9.4 Touch Targets

Interactive elements: minimum **44×44px** hit area on touch. Use `min-h-[44px]` for buttons on mobile. On desktop, the default `h-8` (32px) is acceptable because pointer precision is higher.

---

## 10. Accessibility Guardrails

Non-negotiable. Any violation is a ship-blocker.

- **Semantic HTML:** `<button>` for actions, `<a>` for navigation — never `<div onclick>`
- **Heading hierarchy:** sequential, never skip levels
- **Form labels:** every input has `<label for>` or `aria-label`
- **Focus visible:** every interactive element has a visible focus ring (`focus-visible:ring-2`)
- **Keyboard:** every interactive flow works without a mouse; Tab order follows DOM order; every common action has a shortcut
- **Escape key:** closes modals, dropdowns, popovers, command menu
- **Focus trap:** modals trap focus; return focus to trigger on close
- **ARIA:** `aria-label`, `aria-describedby`, `aria-expanded`, `aria-controls`, `role="alert"` as needed
- **Live regions:** dynamic content uses `aria-live="polite"` (or `assertive` for errors)
- **Contrast:** ≥ 4.5:1 body, ≥ 3:1 large/interactive (see §3.3)
- **Motion:** `motion-reduce:` variant disables or simplifies all non-essential animation
- **Alt text:** informative images have descriptive `alt`; decorative images have `alt=""`
- **Color independence:** never convey state by color alone (pair with icon/text)
- **Shortcut discoverability:** every keyboard shortcut is surfaced in the command menu and on-hover tooltip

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
| 2026-04-15 | 1.0.0 | Initial preset based on Linear aesthetic | Design System Team |

---

**End of DESIGN.md.** If you are an agent and reached here without reading the above, restart from §1.
