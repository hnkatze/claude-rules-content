# DESIGN.md — Claude (Anthropic) Preset

> **Purpose:** This document is the single source of truth for the visual language of this project. Any agent (human or AI) generating UI MUST read this file first and respect its tokens, rules, and guardrails. No arbitrary colors, no arbitrary spacing, no off-scale typography.
>
> **Companion files:** `AGENTS.md` (how to build) · `CLAUDE.md` (engineering rules) · `tailwind.css` / `@theme {}` block (runtime tokens).

---

## 1. Metadata

| Field | Value |
|-------|-------|
| Project | Claude (Anthropic) Preset |
| Version | 1.0.0 (semver) |
| Last updated | 2026-04-15 |
| Owner | Design System Team |
| Stack | Next 15 · Tailwind v4 · TypeScript strict |
| Theme modes | Light (default) · Dark (dual-token strategy) |
| Target platforms | web · mobile-web · native-web |

---

## 2. Brand Identity

### 2.1 Mood & Voice

- **Tone:** editorial-minimal, warm intelligence, calm-confident. The UI should feel like reading a well-designed book by a scholar who also happens to be patient and kind. Nothing rushes you.
- **Inspiration:** Anthropic's editorial typography, the considered whitespace of an art monograph, a notebook's gentle cream pages, the pace of a long-form essay.
- **Anti-inspiration (what we are NOT):** no tech-bro aesthetics, no neon, no crypto gradients, no "AI future" iconography (circuit boards, data streams, glowing cores), no cramped dashboards, no visual urgency that doesn't serve the user.

### 2.2 Design Principles

1. **Calm over urgency** — the interface should never feel like it's demanding; motion, color, and hierarchy serve patience.
2. **Words first** — typography and reading comfort are the primary design surface; chrome recedes to let prose breathe.
3. **Warm neutrals, restrained accent** — peach/rust appears as punctuation, not as decoration; most of the canvas is cream and stone.
4. **Flat with intention** — shadows are nearly absent; hierarchy comes from space, type, and weight, not elevation.

### 2.3 Visual Anti-Patterns (never do)

- ❌ Arbitrary hex colors outside the palette below
- ❌ Font sizes outside the typography scale
- ❌ Padding/margin outside the 4px spacing scale
- ❌ Border radius outside the defined set
- ❌ Shadows outside the elevation system
- ❌ Generic AI-looking gradients (purple→pink, blue→teal diagonal)
- ❌ `transition-all` when a specific property suffices
- ❌ Icon-only buttons without `aria-label`
- ❌ Neon, saturated, or high-chroma accents anywhere
- ❌ "Techy" ornaments — circuit lines, glowing orbs, holographic effects, matrix rain
- ❌ Tight density — we do not pack; we compose

---

## 3. Color System

All colors use **oklch** for perceptual uniformity and P3 wide-gamut support. Every color has a semantic role; raw hex values are forbidden in components.

### 3.1 Primitive Palette (scales)

Each scale is 50 → 950 using oklch. Tokens are defined in `@theme {}` and consumed via Tailwind utilities (`bg-brand-500`, `text-neutral-700`, etc.).

```css
@theme {
  /* Brand — Anthropic peach/rust (hue 40) */
  --color-brand-50:  oklch(0.97 0.02 40);
  --color-brand-100: oklch(0.94 0.04 40);
  --color-brand-200: oklch(0.88 0.06 40);
  --color-brand-300: oklch(0.81 0.09 40);
  --color-brand-400: oklch(0.73 0.11 40);
  --color-brand-500: oklch(0.66 0.12 40); /* PRIMARY — rust peach */
  --color-brand-600: oklch(0.56 0.13 40);
  --color-brand-700: oklch(0.47 0.12 40);
  --color-brand-800: oklch(0.38 0.10 40);
  --color-brand-900: oklch(0.28 0.08 40);
  --color-brand-950: oklch(0.18 0.05 40);

  /* Neutral — warm cream/stone (hue 60, low chroma) */
  --color-neutral-50:  oklch(0.985 0.006 60);  /* cream paper */
  --color-neutral-100: oklch(0.96  0.008 60);
  --color-neutral-200: oklch(0.91  0.010 60);
  --color-neutral-300: oklch(0.84  0.012 60);
  --color-neutral-400: oklch(0.70  0.012 60);
  --color-neutral-500: oklch(0.56  0.012 60);
  --color-neutral-600: oklch(0.44  0.012 60);
  --color-neutral-700: oklch(0.34  0.010 60);
  --color-neutral-800: oklch(0.24  0.008 60);
  --color-neutral-900: oklch(0.17  0.008 60);
  --color-neutral-950: oklch(0.11  0.006 60);

  /* Status — harmonized to the warm editorial palette */
  --color-success-500: oklch(0.62 0.13 150);
  --color-warning-500: oklch(0.76 0.13 70);
  --color-danger-500:  oklch(0.58 0.17 25);
  --color-info-500:    oklch(0.62 0.10 230);
}
```

### 3.2 Semantic Tokens (light ↔ dark pairs)

Components MUST use semantic tokens, not primitives. Each semantic token has a light and dark value bound via `dark:` variants or CSS custom properties. Light is the canonical mode — dark must preserve the same calm, editorial temperament.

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
| `--text-inverse` | On brand surfaces | `white` | `neutral-950` |
| `--accent-primary` | Primary actions | `brand-600` | `brand-400` |
| `--accent-hover` | Primary hover | `brand-700` | `brand-300` |
| `--accent-muted` | Subtle brand | `brand-50` | `brand-900` |

### 3.3 Contrast Contract (non-negotiable)

- Body text vs. surface: **≥ 4.5:1** (WCAG AA) — verified: `neutral-900`/`neutral-50` ≈ 16.5:1 · `neutral-50`/`neutral-950` ≈ 16.9:1
- Large text (≥18pt / 14pt bold): **≥ 3:1**
- Interactive elements vs. adjacent surface: **≥ 3:1** — `brand-600` on `neutral-50` ≈ 4.7:1 · `brand-400` on `neutral-950` ≈ 5.2:1
- Focus ring vs. any background: **≥ 3:1**

Any token pair that fails these ratios is a bug — not a design choice.

### 3.4 Forbidden Color Uses

- Color as the **only** signal for state (always pair with icon/text)
- Pure black (`#000`) on pure white (`#fff`) — use `neutral-900` / `neutral-50` (both cream-warm)
- Red for non-destructive actions
- Green for non-successful states
- Saturated colors > 15% area of any viewport (the palette is deliberately low-chroma)
- High-chroma accents — if a color catches the eye from across the room, it's wrong for this system

---

## 4. Typography

### 4.1 Font Stack

| Role | Family | Fallback | Weight range |
|------|--------|----------|--------------|
| Sans (UI) | Styrene B, Inter | `ui-sans-serif, system-ui, sans-serif` | 400 · 500 · 600 |
| Serif (body/editorial — PRIMARY) | Copernicus, Source Serif 4 | `ui-serif, Georgia, Iowan Old Style, serif` | 400 · 500 · 600 |
| Mono (code) | Styrene Mono, JetBrains Mono | `ui-monospace, SFMono-Regular, monospace` | 400 · 600 |
| Display (marketing only) | Copernicus | — | 500 · 600 |

Note: Body copy defaults to **serif** — this is a serif-forward editorial system. Sans is used for UI chrome (labels, buttons, nav).

### 4.2 Type Scale (fluid, clamp-based)

Prefer `clamp()` over fixed sizes for responsive typography. Scale ratio: **1.333 (perfect fourth — generous)**. Line-heights are wide; tracking on headings is minimal.

| Token | Size (min → max) | Line-height | Tracking | Use |
|-------|------------------|-------------|----------|-----|
| `text-xs` | `0.8125rem` | 1.55 | 0.005em | Captions, labels, badges (sans) |
| `text-sm` | `0.9375rem` | 1.6 | 0 | Secondary UI (sans) |
| `text-base` | `1.0625rem` | 1.7 | 0 | Body copy (serif, reading-grade) |
| `text-lg` | `1.1875rem` | 1.65 | 0 | Lead paragraphs (serif) |
| `text-xl` | `clamp(1.3125rem, 2vw, 1.5rem)` | 1.5 | -0.005em | H4 |
| `text-2xl` | `clamp(1.625rem, 3vw, 2rem)` | 1.4 | -0.01em | H3 |
| `text-3xl` | `clamp(2rem, 4vw, 2.75rem)` | 1.25 | -0.015em | H2 |
| `text-4xl` | `clamp(2.75rem, 6vw, 4rem)` | 1.15 | -0.02em | H1 |
| `text-display` | `clamp(3.25rem, 9vw, 6.5rem)` | 1.05 | -0.025em | Hero only |

### 4.3 Rules

- **Line length:** 55–70 characters for body copy (`max-w-[65ch]`) — reading-first
- **Body default:** `serif` for long-form; `sans` only for UI chrome ≤ `text-sm`
- **Heading hierarchy:** never skip levels (`h1 → h2 → h3`)
- **All-caps:** only for labels ≤ `text-xs`, with `tracking-wider` — used very sparingly
- **Numbers:** `font-variant-numeric: oldstyle-nums` in prose, `tabular-nums` in tables
- **Italic:** welcome in editorial body (titles, emphasis, defined terms); never in buttons or labels
- **Weights:** max 2 per view — default 400, emphasis 500 (serif) or 600 (sans); bold is rare
- **Drop-caps:** permitted in long-form editorial; never in product chrome

---

## 5. Spacing & Layout

### 5.1 Spacing Scale (4px base)

Only these values exist. Any `p-[13px]` is a bug.

`0 · 0.5 · 1 · 1.5 · 2 · 3 · 4 · 5 · 6 · 8 · 10 · 12 · 16 · 20 · 24 · 32 · 40 · 48 · 56 · 64`

(`0.5 = 2px`, `1 = 4px`, `4 = 16px`, `8 = 32px`, `16 = 64px`, etc.)

### 5.2 Density Rules

Claude's system is the most generous of any preset — whitespace is a feature.

| Context | Default gap | Default padding |
|---------|-------------|-----------------|
| Card | — | `p-8` |
| List item | `gap-4` | `py-4 px-5` |
| Form field | `gap-2` (label↔input) | `py-3 px-4` |
| Button | — | `py-3 px-5` (md) |
| Page gutter | — | `px-6 sm:px-8 lg:px-12` |
| Section vertical | `space-y-12` | `py-20 lg:py-32` |
| Prose block | `space-y-6` | — |

### 5.3 Container Widths

| Token | Max width | Use |
|-------|-----------|-----|
| `container-sm` | `640px` | Narrow reading |
| `container-md` | `720px` | Forms, focused flows |
| `container-lg` | `960px` | Product surfaces |
| `container-xl` | `1200px` | Marketing |
| `container-prose` | `65ch` | Long-form content (default for articles) |
| `container-essay` | `720px` | Editorial essays with figure margins |

### 5.4 Radius Scale

Claude favors **soft, generous** radii — every rectangle is a gentle river stone.

`0 · 4px · 8px · 12px · 16px · 20px · 24px · 9999px`

| Token | Value | Use |
|-------|-------|-----|
| `rounded-none` | 0 | Tables, full-bleed only |
| `rounded-sm` | 4px | Tags, inline chips |
| `rounded` | 8px | Small buttons, badges |
| `rounded-md` | 12px | Inputs, default buttons |
| `rounded-lg` | 16px | Cards (default) |
| `rounded-xl` | 20px | Cards (emphasis), modals |
| `rounded-2xl` | 24px | Hero panels, feature blocks |
| `rounded-full` | 9999px | Avatars, pills |

---

## 6. Depth & Elevation

Shadows are the exception, not the rule. The Claude system is mostly flat — hierarchy comes from space and typography. When a shadow is used, it is diffuse and warm-tinted.

| Token | Value | Use |
|-------|-------|-----|
| `shadow-none` | — | Default (95% of surfaces) |
| `shadow-xs` | `0 1px 2px oklch(0.24 0.01 60 / 0.04)` | Very subtle separation (rare) |
| `shadow-sm` | `0 2px 8px oklch(0.24 0.01 60 / 0.05)` | Popovers, dropdowns at rest |
| `shadow-md` | `0 8px 24px oklch(0.24 0.01 60 / 0.07)` | Raised modals (rare) |
| `shadow-lg` | `0 16px 48px oklch(0.24 0.01 60 / 0.09)` | Primary modals |
| `shadow-xl` | `0 32px 80px oklch(0.24 0.01 60 / 0.12)` | Hero overlays (marketing only) |
| `shadow-inner` | — (unused) | Claude does not use inset shadows |

**Dark mode:** shadows use `oklch(0 0 0 / 0.5+)` paired with a `1px border-subtle`. Shadow alone doesn't carry on dark; the border does the lifting.

**Rule:** if you can express hierarchy with a border + space, prefer that over a shadow.

---

## 7. Motion

### 7.1 Durations

Claude motion is slow and intentional. Anything below 200ms feels twitchy against the calm aesthetic.

| Token | Value | Use |
|-------|-------|-----|
| `duration-200` | 200ms | Minimum — color state changes |
| `duration-300` | 300ms | Default transitions, hover |
| `duration-400` | 400ms | Component mount, dropdowns |
| `duration-500` | 500ms | Modals, cards |
| `duration-700` | 700ms | Page transitions |
| `duration-1000` | 1000ms | Hero entrances, editorial reveals |

### 7.2 Easing

| Token | Curve | Use |
|-------|-------|-----|
| `ease-linear` | `linear` | Progress bars only |
| `ease-out` | `cubic-bezier(0.16, 1, 0.3, 1)` | Entering elements (DEFAULT) |
| `ease-in` | `cubic-bezier(0.7, 0, 0.84, 0)` | Exiting elements |
| `ease-in-out` | `cubic-bezier(0.65, 0, 0.35, 1)` | Loops, back-and-forth |
| `ease-out-expo` | `cubic-bezier(0.19, 1, 0.22, 1)` | Claude-signature long tail |

### 7.3 Motion Rules

- **Default transition:** `transition-colors duration-300 ease-out`
- **Never `transition-all`** — specify the property
- **Always respect `motion-reduce:`** — disable or reduce any non-essential motion
- **Entrance:** fade + translate-y-1 (4px) max, with `ease-out-expo`; never from outside viewport
- **Exit:** fade only (translate causes layout shift perception)
- **Loading:** `animate-pulse` for skeletons, `animate-spin` for spinners, never both; prefer skeletons for calmer feedback
- **No bounces, no overshoots** — motion is always settling, never oscillating
- **Editorial reveals:** staggered fades on long-form content are permitted at 1000ms with 50ms stagger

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
  padding: py-3 px-5
  radius: rounded-md (12px)
  font: sans text-sm font-medium (500)
  height: h-11
  transition: transition-colors duration-300 ease-out
  focus: ring-2 ring-offset-2 ring-accent-primary/40 ring-offset-surface-base
  disabled: opacity-50 cursor-not-allowed
  loading: spinner replaces text, width locked

Secondary (md):
  bg: surface-raised → hover: neutral-100 (dark: neutral-800)
  text: text-primary
  border: 1px border-default → hover: border-strong
  shadow: none (Claude prefers flat)

Ghost (md):
  bg: transparent → hover: neutral-100/60 (dark: neutral-800/60)
  text: text-secondary → hover: text-primary

Link:
  bg: transparent
  text: text-primary underline underline-offset-4 decoration-border-default
  hover: decoration-accent-primary
  (preferred for inline editorial CTAs)

Sizes:
  sm: h-9  py-2 px-4   text-sm
  md: h-11 py-3 px-5   text-sm
  lg: h-13 py-3.5 px-6 text-base
```

Required: always has accessible name (text or `aria-label` for icon-only). Buttons are generous and uncramped — never below `h-9`.

### 8.2 Input

**Variants:** `text · email · password · number · search · textarea`
**States:** `default · focus · error · disabled · readonly`

```
Default:
  bg: surface-raised
  border: 1px border-default
  text: text-primary (sans)
  placeholder: text-tertiary
  padding: py-3 px-4
  radius: rounded-md (12px)
  font: sans text-sm
  height: h-11 (md)

Focus:
  border: accent-primary
  ring: ring-4 ring-accent-primary/15
  outline: none

Error:
  border: danger-500
  ring: ring-4 ring-danger-500/15
  + error message below (text-xs text-danger-500 role="alert")
```

Always has associated `<label>` (or `aria-label`). Error messages reference input via `aria-describedby`. Focus ring is wide (4px) and low-opacity — a gentle halo, not a glare.

### 8.3 Card

**Variants:** `flat · raised · interactive`

```
Flat (default — preferred):
  bg: surface-raised
  border: 1px border-subtle
  radius: rounded-lg (16px)
  padding: p-8
  shadow: none

Raised:
  bg: surface-raised
  shadow: shadow-xs
  radius: rounded-lg
  padding: p-8
  (used sparingly — only when elevation carries meaning)

Interactive:
  + cursor-pointer
  + transition: transition-colors duration-300
  + hover: border-default (one step stronger)
  + focus-visible: ring-2 ring-accent-primary/40 ring-offset-2
  (no translate, no shadow change — Claude does not lift)
```

### 8.4 Navigation

**Variants:** `top-bar · side-bar · breadcrumb · tabs`

- **Top-bar:** `h-16` · `surface-base` · `border-b border-subtle` · NO backdrop-blur (keep it honest and flat)
- **Side-bar:** `w-72` (generous) · item height `h-11` · active state uses `accent-muted` bg + `text-primary` text + no indicator bar (type weight carries active state: active item is `font-medium`, inactive is `font-normal`)
- **Breadcrumb:** `text-sm text-secondary` · separator `·` (middle dot, serif) with `text-tertiary` · last item `text-primary`
- **Tabs:** underline style with `underline-offset-8` — sitting far below the text, active `decoration-accent-primary decoration-2`, inactive `decoration-transparent hover:decoration-border-default`

### 8.5 Modal / Dialog

```
Overlay: bg-neutral-950/40 backdrop-blur-[2px] (barely-there blur)
Container: surface-overlay · rounded-xl (20px) · shadow-lg · max-w-lg · p-8
Entrance: fade + translate-y-2 → 0 · duration-400 ease-out-expo
Focus: trap inside, return to trigger on close
Dismiss: Esc key · overlay click · close button (top-right, ghost)
```

### 8.6 Toast / Notification

```
Position: bottom-right (desktop) · bottom-center (mobile)
Duration: 6s default · 10s for errors · sticky for actions
Variants: info · success · warning · danger
Layout: icon (20px) + message + optional action (link style) + close (×)
Width: w-96, max-w-[calc(100vw-3rem)]
Border: 1px border-subtle (instead of shadow)
Max stack: 3 visible, others queued
aria-live: polite (info/success) · assertive (warning/danger)
```

### 8.7 Form Layout

- Labels: always above inputs, `text-sm font-medium text-primary` (sans), `mb-2`
- Help text: `text-sm text-secondary`, `mt-2`
- Error text: `text-sm text-danger-500`, `mt-2`, `role="alert"`
- Required indicator: `*` after label in `text-danger-500`, with `aria-required`
- Field groups: `fieldset` + `legend`, `gap-6` between fields (spacious)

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
  <div class="grid grid-cols-1 @md:grid-cols-2 gap-8">
    ...
  </div>
</article>
```

### 9.3 Mobile-First Rule

Base styles target smallest screen. Use `sm: md: lg:` to scale up. **Never use `max-*:` prefixes** for layout — it reads backwards.

### 9.4 Touch Targets

Interactive elements: minimum **44×44px** hit area on touch. The default `h-11` (44px) already satisfies this — Claude's generous sizing means touch is usually free.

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
- **Motion:** `motion-reduce:` variant disables or simplifies all non-essential animation — doubly important given Claude's longer default durations
- **Alt text:** informative images have descriptive `alt`; decorative images have `alt=""`
- **Color independence:** never convey state by color alone (pair with icon/text)
- **Reading comfort:** body font-size floor 17px on desktop, 16px on mobile; line-length capped at 70ch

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
| 2026-04-15 | 1.0.0 | Initial preset based on Claude (Anthropic) aesthetic | Design System Team |

---

**End of DESIGN.md.** If you are an agent and reached here without reading the above, restart from §1.
