# DESIGN.md — Stripe Preset

> **Purpose:** This document is the single source of truth for the visual language of this project. Any agent (human or AI) generating UI MUST read this file first and respect its tokens, rules, and guardrails. No arbitrary colors, no arbitrary spacing, no off-scale typography.
>
> **Companion files:** `AGENTS.md` (how to build) · `CLAUDE.md` (engineering rules) · `tailwind.css` / `@theme {}` block (runtime tokens).

---

## 1. Metadata

| Field | Value |
|-------|-------|
| Project | Stripe Preset |
| Version | 1.0.0 (semver) |
| Last updated | 2026-04-15 |
| Owner | Design System Team |
| Stack | Next 15 · Tailwind v4 · TypeScript strict |
| Theme modes | Light (default) · Dark (dual-token strategy) |
| Target platforms | web · mobile-web · native-web |

---

## 2. Brand Identity

### 2.1 Mood & Voice

- **Tone:** warm, editorial, trustworthy, documentation-grade. Financial infrastructure explained in plain language; the UI must feel like it was copy-edited by a thoughtful human.
- **Inspiration:** Stripe's documentation warmth, the quiet confidence of a well-bound book, a dashboard that reads like prose, code samples rendered with typographic care.
- **Anti-inspiration (what we are NOT):** no aggressive animations, no maximalism, no crypto-bro gradients, no dense "hacker-terminal" density, no neon dark-mode accents, no hero illustrations trying to look "playful."

### 2.2 Design Principles

1. **Clarity over cleverness** — documentation-grade language and layout; nothing should require a legend.
2. **Warmth in the details** — neutrals carry a subtle cream tint; corners are generous; shadows are soft.
3. **Dual-theme parity** — every surface must work equally well in light and dark; dark is not an afterthought.
4. **Prose-friendly** — long-form reading is a first-class use case; line-length and line-height are generous.

### 2.3 Visual Anti-Patterns (never do)

- ❌ Arbitrary hex colors outside the palette below
- ❌ Font sizes outside the typography scale
- ❌ Padding/margin outside the 4px spacing scale
- ❌ Border radius outside the defined set
- ❌ Shadows outside the elevation system
- ❌ Generic AI-looking gradients (purple→pink, blue→teal diagonal)
- ❌ `transition-all` when a specific property suffices
- ❌ Icon-only buttons without `aria-label`
- ❌ High-contrast neon accents in dark mode
- ❌ Motion durations below 150ms (it feels jittery against the warm aesthetic)

---

## 3. Color System

All colors use **oklch** for perceptual uniformity and P3 wide-gamut support. Every color has a semantic role; raw hex values are forbidden in components.

### 3.1 Primitive Palette (scales)

Each scale is 50 → 950 using oklch. Tokens are defined in `@theme {}` and consumed via Tailwind utilities (`bg-brand-500`, `text-neutral-700`, etc.).

```css
@theme {
  /* Brand — Stripe indigo/purple (hue 272) */
  --color-brand-50:  oklch(0.97 0.02 272);
  --color-brand-100: oklch(0.93 0.04 272);
  --color-brand-200: oklch(0.86 0.07 272);
  --color-brand-300: oklch(0.77 0.11 272);
  --color-brand-400: oklch(0.68 0.14 272);
  --color-brand-500: oklch(0.58 0.16 272); /* PRIMARY — Stripe indigo */
  --color-brand-600: oklch(0.50 0.16 272);
  --color-brand-700: oklch(0.42 0.14 272);
  --color-brand-800: oklch(0.34 0.11 272);
  --color-brand-900: oklch(0.25 0.08 272);
  --color-brand-950: oklch(0.17 0.05 272);

  /* Neutral — warm, slightly-cream (hue 75, very low chroma) */
  --color-neutral-50:  oklch(0.985 0.004 75);
  --color-neutral-100: oklch(0.965 0.006 75);
  --color-neutral-200: oklch(0.92  0.008 75);
  --color-neutral-300: oklch(0.85  0.010 75);
  --color-neutral-400: oklch(0.70  0.010 75);
  --color-neutral-500: oklch(0.56  0.010 75);
  --color-neutral-600: oklch(0.44  0.010 75);
  --color-neutral-700: oklch(0.34  0.010 75);
  --color-neutral-800: oklch(0.24  0.010 75);
  --color-neutral-900: oklch(0.17  0.008 75);
  --color-neutral-950: oklch(0.11  0.006 75);

  /* Status — harmonized to the warm palette */
  --color-success-500: oklch(0.65 0.15 155);
  --color-warning-500: oklch(0.80 0.14 80);
  --color-danger-500:  oklch(0.60 0.20 25);
  --color-info-500:    oklch(0.66 0.13 230);
}
```

### 3.2 Semantic Tokens (light ↔ dark pairs)

Components MUST use semantic tokens, not primitives. Each semantic token has a light and dark value bound via `dark:` variants or CSS custom properties. Both themes are first-class; design and verify in both.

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
| `--text-secondary` | Captions, meta | `neutral-600` | `neutral-300` |
| `--text-tertiary` | Placeholders | `neutral-500` | `neutral-400` |
| `--text-inverse` | On brand surfaces | `white` | `white` |
| `--accent-primary` | Primary actions | `brand-600` | `brand-400` |
| `--accent-hover` | Primary hover | `brand-700` | `brand-300` |
| `--accent-muted` | Subtle brand | `brand-50` | `brand-900` |

### 3.3 Contrast Contract (non-negotiable)

- Body text vs. surface: **≥ 4.5:1** (WCAG AA) — verified: `neutral-900`/`neutral-50` ≈ 16.8:1 · `neutral-50`/`neutral-950` ≈ 17.2:1
- Large text (≥18pt / 14pt bold): **≥ 3:1**
- Interactive elements vs. adjacent surface: **≥ 3:1** — `brand-600` on `neutral-50` ≈ 5.9:1 · `brand-400` on `neutral-950` ≈ 6.0:1
- Focus ring vs. any background: **≥ 3:1**

Every semantic pair above is contrast-verified. Any pair that regresses is a bug.

### 3.4 Forbidden Color Uses

- Color as the **only** signal for state (always pair with icon/text)
- Pure black (`#000`) on pure white (`#fff`) — use `neutral-900` / `neutral-50`
- Red for non-destructive actions
- Green for non-successful states
- Saturated colors > 25% area of any viewport
- Brand indigo used as a full-bleed background for large areas (it's a CTA color, not a canvas)

---

## 4. Typography

### 4.1 Font Stack

| Role | Family | Fallback | Weight range |
|------|--------|----------|--------------|
| Sans (UI) | Söhne, Inter | `ui-sans-serif, system-ui, sans-serif` | 400 · 500 · 600 · 700 |
| Serif (editorial) | Söhne Breit, Source Serif 4 | `ui-serif, Georgia, serif` | 400 · 600 |
| Mono (code) | Söhne Mono, JetBrains Mono | `ui-monospace, SFMono-Regular, monospace` | 400 · 600 |
| Display (marketing only) | Söhne | — | 600 · 700 |

### 4.2 Type Scale (fluid, clamp-based)

Prefer `clamp()` over fixed sizes for responsive typography. Scale ratio: **1.250 (major third)**. Line-heights are generous — this is a reading environment.

| Token | Size (min → max) | Line-height | Tracking | Use |
|-------|------------------|-------------|----------|-----|
| `text-xs` | `0.75rem` | 1.5 | 0.01em | Captions, labels, badges |
| `text-sm` | `0.875rem` | 1.55 | 0 | Secondary UI, table body |
| `text-base` | `1rem` | 1.65 | 0 | Body copy (prose-grade) |
| `text-lg` | `1.125rem` | 1.6 | 0 | Subhead, lead paragraphs |
| `text-xl` | `clamp(1.25rem, 2vw, 1.5rem)` | 1.45 | -0.005em | H4 |
| `text-2xl` | `clamp(1.5rem, 3vw, 1.875rem)` | 1.35 | -0.01em | H3 |
| `text-3xl` | `clamp(1.875rem, 4vw, 2.5rem)` | 1.25 | -0.015em | H2 |
| `text-4xl` | `clamp(2.5rem, 6vw, 3.75rem)` | 1.15 | -0.02em | H1 |
| `text-display` | `clamp(3rem, 8vw, 6rem)` | 1.05 | -0.025em | Hero only |

### 4.3 Rules

- **Line length:** 55–75 characters for body copy (`max-w-prose` or `max-w-[68ch]`) — this is prose-first
- **Heading hierarchy:** never skip levels (`h1 → h2 → h3`)
- **All-caps:** only for labels ≤ `text-xs`, with `tracking-wider`
- **Numbers:** `font-variant-numeric: tabular-nums` in tables and invoices; `lining-nums` in body prose
- **No italic** for UI labels or buttons (reserve for editorial emphasis and defined terms)
- **Weights:** max 3 per view — default 400, emphasis 500, strong 600
- **Docs prose:** `text-base` with `leading-relaxed` (1.625) is the documentation baseline

---

## 5. Spacing & Layout

### 5.1 Spacing Scale (4px base)

Only these values exist. Any `p-[13px]` is a bug.

`0 · 0.5 · 1 · 1.5 · 2 · 3 · 4 · 5 · 6 · 8 · 10 · 12 · 16 · 20 · 24 · 32 · 40 · 48 · 56 · 64`

(`0.5 = 2px`, `1 = 4px`, `4 = 16px`, `8 = 32px`, `16 = 64px`, etc.)

### 5.2 Density Rules

Stripe is generous with whitespace — prefer the looser padding.

| Context | Default gap | Default padding |
|---------|-------------|-----------------|
| Card | — | `p-6` |
| List item | `gap-3` | `py-3 px-4` |
| Form field | `gap-2` (label↔input) | `py-2.5 px-3.5` |
| Button | — | `py-2.5 px-4` (md) |
| Page gutter | — | `px-4 sm:px-6 lg:px-8` |
| Section vertical | `space-y-10` | `py-16 lg:py-24` |
| Docs block | `space-y-6` | — |

### 5.3 Container Widths

| Token | Max width | Use |
|-------|-----------|-----|
| `container-sm` | `640px` | Narrow reading |
| `container-md` | `768px` | Forms, focused flows |
| `container-lg` | `1024px` | Dashboards |
| `container-xl` | `1280px` | Marketing |
| `container-docs` | `880px` | Documentation pages (prose + code) |
| `container-prose` | `68ch` | Long-form content |

### 5.4 Radius Scale

Stripe uses medium-large radii — softer, friendlier than technical tools.

`0 · 4px · 6px · 8px · 10px · 12px · 16px · 24px · 9999px`

| Token | Value | Use |
|-------|-------|-----|
| `rounded-none` | 0 | Tables, full-bleed |
| `rounded-sm` | 4px | Tags, chips, inline code |
| `rounded` | 6px | Small buttons, badges |
| `rounded-md` | 8px | Default inputs, buttons (default) |
| `rounded-lg` | 10px | Cards (default) |
| `rounded-xl` | 12px | Cards (emphasis), dropdowns |
| `rounded-2xl` | 16px | Modals, overlays |
| `rounded-3xl` | 24px | Hero panels, marketing |
| `rounded-full` | 9999px | Avatars, pills |

---

## 6. Depth & Elevation

Shadows are soft and diffuse — warm rather than crisp. They convey hierarchy without shouting.

| Token | Value | Use |
|-------|-------|-----|
| `shadow-none` | — | Default, flat |
| `shadow-xs` | `0 1px 2px oklch(0.24 0.01 75 / 0.05)` | Subtle separation |
| `shadow-sm` | `0 2px 4px oklch(0.24 0.01 75 / 0.06), 0 1px 2px oklch(0.24 0.01 75 / 0.04)` | Cards at rest |
| `shadow-md` | `0 6px 16px oklch(0.24 0.01 75 / 0.08), 0 2px 6px oklch(0.24 0.01 75 / 0.05)` | Cards on hover |
| `shadow-lg` | `0 16px 32px oklch(0.24 0.01 75 / 0.10), 0 6px 12px oklch(0.24 0.01 75 / 0.06)` | Popovers, dropdowns |
| `shadow-xl` | `0 32px 64px oklch(0.24 0.01 75 / 0.14), 0 12px 24px oklch(0.24 0.01 75 / 0.08)` | Modals |
| `shadow-inner` | `inset 0 1px 3px oklch(0.24 0.01 75 / 0.06)` | Input depth |

**Dark mode:** shadows use `oklch(0 0 0 / 0.5+)` with longer blur and are paired with a `1px border-subtle` — soft shadows alone don't read on dark surfaces.

---

## 7. Motion

### 7.1 Durations

Stripe motion is gentle — durations skew slightly longer for a calm feel.

| Token | Value | Use |
|-------|-------|-----|
| `duration-150` | 150ms | Minimum — color state changes |
| `duration-200` | 200ms | Default transitions, hover |
| `duration-250` | 250ms | Component mount, dropdowns |
| `duration-300` | 300ms | Modal entrance, cards |
| `duration-500` | 500ms | Page transitions |
| `duration-700` | 700ms | Hero entrances, marketing reveals |

### 7.2 Easing

| Token | Curve | Use |
|-------|-------|-----|
| `ease-linear` | `linear` | Progress bars only |
| `ease-out` | `cubic-bezier(0.16, 1, 0.3, 1)` | Entering elements (DEFAULT) |
| `ease-in` | `cubic-bezier(0.7, 0, 0.84, 0)` | Exiting elements |
| `ease-in-out` | `cubic-bezier(0.65, 0, 0.35, 1)` | Loops, back-and-forth |
| `ease-gentle` | `cubic-bezier(0.25, 0.1, 0.25, 1)` | Stripe-signature calm ease |

### 7.3 Motion Rules

- **Default transition:** `transition-colors duration-200 ease-out`
- **Never `transition-all`** — specify the property
- **Always respect `motion-reduce:`** — disable or reduce any non-essential motion
- **Entrance:** fade + translate-y-2 (8px) max; never from outside viewport
- **Exit:** fade only (translate causes layout shift perception)
- **Loading:** `animate-pulse` for skeletons, `animate-spin` for spinners, never both
- **No aggressive bounces** — springs use damped curves; overshoot is prohibited in product surfaces

---

## 8. Components

Each component spec is the **contract**. Agents must match these shapes exactly.

### 8.1 Button

**Variants:** `primary · secondary · ghost · danger · link`
**Sizes:** `sm · md (default) · lg`
**States:** `default · hover · active · focus-visible · disabled · loading`

```
Primary (md):
  bg: accent-primary → hover: accent-hover → active: brand-800
  text: text-inverse
  padding: py-2.5 px-4
  radius: rounded-md (8px)
  font: text-sm font-medium (500)
  height: h-10
  transition: transition-colors duration-200 ease-out
  focus: ring-2 ring-offset-2 ring-accent-primary/50 ring-offset-surface-base
  disabled: opacity-50 cursor-not-allowed
  loading: spinner replaces text, width locked

Secondary (md):
  bg: surface-raised → hover: neutral-100 (dark: neutral-800)
  text: text-primary
  border: 1px border-default → hover: border-strong
  shadow: shadow-xs (subtle lift)

Ghost (md):
  bg: transparent → hover: surface-sunken
  text: text-secondary → hover: text-primary
  border: transparent

Sizes:
  sm: h-8  py-1.5 px-3   text-sm
  md: h-10 py-2.5 px-4   text-sm
  lg: h-12 py-3   px-5   text-base
```

Required: always has accessible name (text or `aria-label` for icon-only). Prefer text + icon for CTAs.

### 8.2 Input

**Variants:** `text · email · password · number · search · textarea`
**States:** `default · focus · error · disabled · readonly`

```
Default:
  bg: surface-raised (white in light, neutral-900 in dark)
  border: 1px border-default
  text: text-primary
  placeholder: text-tertiary
  padding: py-2.5 px-3.5
  radius: rounded-md (8px)
  font: text-sm
  height: h-10 (md)
  shadow: shadow-xs

Focus:
  border: accent-primary
  ring: ring-4 ring-accent-primary/15
  outline: none

Error:
  border: danger-500
  ring: ring-4 ring-danger-500/15
  + error message below (text-xs text-danger-500 role="alert")
```

Always has associated `<label>` (or `aria-label`). Error messages reference input via `aria-describedby`. Ring is wider (4px) than Linear — softer, more pillowy focus state.

### 8.3 Card

**Variants:** `flat · raised · interactive`

```
Flat:
  bg: surface-raised
  border: 1px border-subtle
  radius: rounded-lg (10px)
  padding: p-6

Raised:
  bg: surface-raised
  shadow: shadow-sm → hover: shadow-md (if interactive)
  radius: rounded-lg
  padding: p-6

Interactive:
  + cursor-pointer
  + transition: transition-[transform,box-shadow] duration-200
  + hover: -translate-y-0.5 (2px lift)
  + focus-visible: ring-2 ring-accent-primary/50 ring-offset-2
```

### 8.4 Navigation

**Variants:** `top-bar · side-bar · breadcrumb · tabs`

- **Top-bar:** `h-16` · `surface-raised` · `border-b border-subtle` · sticky with `backdrop-blur-md bg-surface-base/80` when scrolled
- **Side-bar:** `w-64` · collapsible to `w-16` · item height `h-10` · active state uses `accent-muted` bg + `accent-primary` text + left 2px `border-l-2 border-accent-primary`
- **Breadcrumb:** `text-sm text-secondary` · separator `/` with `text-tertiary` · last item `text-primary`
- **Tabs:** underline style (`border-b-2`), active `border-accent-primary text-primary`, inactive `border-transparent text-secondary hover:text-primary hover:border-border-subtle`

### 8.5 Modal / Dialog

```
Overlay: bg-neutral-950/50 backdrop-blur-sm
Container: surface-overlay · rounded-2xl · shadow-xl · max-w-lg · p-6
Entrance: fade + scale-95 → 100 + translate-y-2 → 0 · duration-250 ease-gentle
Focus: trap inside, return to trigger on close
Dismiss: Esc key · overlay click · close button (top-right, ghost)
```

### 8.6 Toast / Notification

```
Position: top-right (desktop) · top-center (mobile)
Duration: 5s default · 8s for errors · sticky for actions
Variants: info · success · warning · danger
Layout: icon (20px) + message (headline + optional body) + optional action + close (×)
Width: w-96, max-w-[calc(100vw-2rem)]
Max stack: 3 visible, others queued
aria-live: polite (info/success) · assertive (warning/danger)
```

### 8.7 Form Layout

- Labels: always above inputs, `text-sm font-medium text-primary`, `mb-2`
- Help text: `text-sm text-secondary`, `mt-1.5`
- Error text: `text-sm text-danger-500`, `mt-1.5`, `role="alert"`
- Required indicator: `*` after label in `text-danger-500`, with `aria-required`
- Field groups: `fieldset` + `legend`, `gap-5` between fields (generous)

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
  <div class="grid grid-cols-1 @md:grid-cols-2 @lg:grid-cols-3 gap-6">
    ...
  </div>
</article>
```

### 9.3 Mobile-First Rule

Base styles target smallest screen. Use `sm: md: lg:` to scale up. **Never use `max-*:` prefixes** for layout — it reads backwards.

### 9.4 Touch Targets

Interactive elements: minimum **44×44px** hit area on touch. Use `min-h-[44px]` for buttons on mobile. The default `h-10` (40px) must be uplifted to `h-11` on touch breakpoints.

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
- **Contrast:** ≥ 4.5:1 body, ≥ 3:1 large/interactive (see §3.3); verified in BOTH themes
- **Motion:** `motion-reduce:` variant disables or simplifies all non-essential animation
- **Alt text:** informative images have descriptive `alt`; decorative images have `alt=""`
- **Color independence:** never convey state by color alone (pair with icon/text)
- **Docs readability:** reading line-length capped at 75ch; font-size floor of 16px for body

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
| 2026-04-15 | 1.0.0 | Initial preset based on Stripe aesthetic | Design System Team |

---

**End of DESIGN.md.** If you are an agent and reached here without reading the above, restart from §1.
