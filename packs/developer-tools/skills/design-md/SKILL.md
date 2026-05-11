---
name: design-md
description: >
  Create, validate, and sync a project-wide DESIGN.md — a plain-text design system
  document that any agent reads before generating UI. Ensures consistent visual
  language across components and eliminates the "generic AI look".
  Trigger: When user says "create a design system", "generate DESIGN.md",
  "init design-md", "validate design system", "sync tokens", "extract design",
  or mentions a DESIGN.md workflow.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, WebFetch
---

## When to Use

- User starts a new project and wants a design system baseline
- Existing project has inconsistent colors, spacing, or typography (drift)
- User wants to sync `DESIGN.md` tokens into Tailwind v4 `@theme {}`
- User wants to audit code against the project's `DESIGN.md`
- User wants to extract a `DESIGN.md` from an existing site or reference
- User says: "design-md init", "design-md validate", "design-md sync", "design-md extract"

---

## Core Principles

1. **DESIGN.md is the single source of truth** — tokens live here, code consumes them
2. **Opinionated, not optional** — every section has rules, not suggestions
3. **Bidirectional** — doc ↔ Tailwind `@theme` stays in sync automatically
4. **Auditable** — every rule in DESIGN.md must be machine-verifiable
5. **Stack-aware** — output uses Tailwind v4, oklch, container queries, `motion-reduce:` by default
6. **No invention** — if DESIGN.md is silent, ASK; never guess

---

## Subcommands

This skill has four operations. Detect intent from user phrasing:

| Phrase | Subcommand |
|--------|------------|
| "init", "create", "generate a design system", "new design-md" | `init` |
| "validate", "audit design", "check drift", "verify tokens" | `validate` |
| "sync", "update tokens", "regenerate @theme", "apply to tailwind" | `sync` |
| "extract", "from this site", "reverse-engineer", "clone design of" | `extract` |

If intent is ambiguous, ask which operation before doing anything.

---

## Subcommand: `init`

Generate a new `DESIGN.md` at the project root using the canonical template.

### Process

**Step 1 — Detect the stack.** Read:
- `package.json` (framework, Tailwind version)
- `tailwind.config.*` or `src/styles/*.css` with `@import "tailwindcss"` (v4)
- `angular.json`, `next.config.*`, `astro.config.*`
- Existing `AGENTS.md`, `CLAUDE.md` (to avoid contradicting)

**Step 2 — Ask the wizard.** Prompt the user in this exact order, one question at a time:

1. **Project name** (string)
2. **Mood / voice** (pick one or custom): `minimal · editorial · playful · technical · luxurious · energetic`
3. **Inspiration** (2–4 references, e.g. "Linear, Stripe")
4. **Anti-inspiration** (what it should NOT look like)
5. **Primary brand hue** (oklch hue angle 0–360, or a hex to convert)
6. **Neutral temperature**: `warm · cool · true`
7. **Font stack**: `system · Inter · Geist · custom`
8. **Density**: `comfortable · compact · spacious`
9. **Theme modes**: `light-only · dark-only · both` (default: `both`)
10. **Target platforms**: `web · mobile-web · both`

**Step 3 — Generate the file.** Read the template at:

```
~/.claude/skills/design-md/DESIGN.template.md
```

Replace `{{placeholders}}` with wizard answers. Compute:
- Color scales (oklch 50→950) from the brand hue using harmonic ratios
- Semantic token pairs from the neutral temperature
- Contrast ratios for every token pair (drop any that fail WCAG AA)

**Step 4 — Write output.** Write to `./DESIGN.md` (project root). If one exists, **do not overwrite** — diff and ask.

**Step 5 — Offer next step.** Suggest running `design-md sync` to wire tokens into Tailwind.

---

## Subcommand: `validate`

Audit the project code against the rules in `DESIGN.md`.

### Process

**Step 1 — Load DESIGN.md.** Parse §3 (colors), §4 (typography), §5 (spacing), §6 (depth), §7 (motion), §8 (components), §10 (a11y).

**Step 2 — Scan code.** Glob project source:

```
src/**/*.{ts,tsx,html,vue,astro,svelte,css,scss}
```

**Step 3 — Detect drift.** Flag these violations:

| Rule | Violation example |
|------|-------------------|
| Color must be a token | `bg-[#ff0000]`, `text-red-500` (raw), `color: red` |
| Spacing must be on scale | `p-[13px]`, `margin: 7px` |
| Typography on scale | `text-[15px]`, `font-size: 17px` |
| Radius on scale | `rounded-[5px]` |
| Shadow on scale | inline `box-shadow` |
| No `transition-all` | `transition-all` anywhere |
| Motion-reduce required | `animate-*` without `motion-reduce:` |
| Dark mode required | color utility without `dark:` pair |
| A11y: icon button | `<button>` with only icon, no `aria-label` |
| A11y: label | `<input>` without associated `<label>` |

**Step 4 — Report.** Output as GitHub-issue-style checklist. Group by severity:
- 🔴 **CRITICAL** — breaks a11y contract or contrast contract
- 🟡 **WARNING** — drift from token scale
- 🔵 **SUGGESTION** — opportunity to improve

**Step 5 — Offer fix.** Suggest running `autofix` skill for auto-correctable violations.

---

## Subcommand: `sync`

Generate or update the Tailwind v4 `@theme {}` block from `DESIGN.md`.

### Process

**Step 1 — Parse `DESIGN.md` §3 (Color System).** Extract primitive palette and semantic tokens.

**Step 2 — Locate the CSS entry.** Look for:

```
src/styles/globals.css
src/styles.css
src/app.css
app/globals.css
```

First file containing `@import "tailwindcss"` wins.

**Step 3 — Generate `@theme {}` block.**

```css
@theme {
  /* Brand scale */
  --color-brand-50: oklch(...);
  /* ... */

  /* Semantic tokens */
  --color-surface-base: var(--color-neutral-50);
  /* ... */

  /* Typography */
  --font-sans: {{...}};
  /* ... */
}

@layer base {
  :root { /* light mode semantic bindings */ }
  .dark { /* dark mode semantic bindings */ }
}
```

**Step 4 — Write output.** If `@theme` already exists, **diff and show the user before overwriting**. Preserve any user-added tokens not in DESIGN.md (append them at the bottom with a comment marker).

**Step 5 — Verify.** Suggest running `ng build` / `next build` / `astro check` to confirm nothing broke.

---

## Subcommand: `extract`

Reverse-engineer a `DESIGN.md` from a live URL, screenshot, or existing codebase.

### Process

**Step 1 — Source type.** Ask: URL · screenshot path · local codebase path.

**Step 2a — From URL.** Use `WebFetch` with a focused prompt:
- Extract hero colors (top 5 by frequency)
- Extract font families (from `font-family` CSS)
- Extract heading sizes (from `h1–h6` computed styles)
- Extract button patterns (padding, radius, shadow)
- Capture mood descriptors

**Step 2b — From screenshot.** Read the image (Claude reads images natively). Identify palette, typography tiers, component shapes.

**Step 2c — From codebase.** Scan for `@theme`, existing tokens, repeated utility patterns. Infer the design system from code.

**Step 3 — Normalize.** Convert raw hex → oklch. Snap sizes to nearest scale value. Flag anything off-scale for the user to confirm.

**Step 4 — Generate draft.** Fill the template. Mark extracted-but-uncertain fields with `{{REVIEW}}`.

**Step 5 — Review loop.** Show the user the draft. Ask which `{{REVIEW}}` fields to keep, adjust, or drop.

**Step 6 — Save.** Write to `./DESIGN.extracted.md` (never overwrite an existing DESIGN.md without explicit confirmation).

---

## Integration Points

This skill connects with others:

| Skill | Integration |
|-------|-------------|
| `frontend-design` | Reads `DESIGN.md` before generating components |
| `audit-styles` | Validates code against §3, §5, §6 of DESIGN.md |
| `audit-a11y` | Validates code against §10 |
| `autofix` | Auto-corrects drift detected by `validate` |
| `responsive` | Uses breakpoints and container query rules from §9 |
| `figma-generate-library` | Syncs DESIGN.md ↔ Figma variables |

When any of these skills run in a project with `DESIGN.md`, they MUST read it first.

---

## Conventions & Best Practices

### File Location
- `./DESIGN.md` at project root, always
- Never in `docs/`, `src/`, or nested — agents look at root first
- Paired with `AGENTS.md` and `CLAUDE.md` (same level)

### Versioning
- Semantic version in §1 (Metadata)
- Update changelog in §12 on every change
- Breaking changes (removed tokens, renamed semantic roles) → bump major
- New tokens or sections → bump minor
- Typo fixes, clarifications → bump patch

### Writing Style
- Imperative, contract-like prose ("Use X", not "You might want X")
- Tables over paragraphs for structured data
- Code blocks with language hints
- English only — even in Spanish-speaking projects the doc is English for tooling compatibility

### What NOT to do
- ❌ Duplicate Tailwind defaults — only document deviations or semantic layers
- ❌ Inline marketing copy ("our brand stands for...") — keep it operational
- ❌ Reference external docs as source of truth — DESIGN.md IS the source
- ❌ Leave `{{placeholders}}` in a committed file — the wizard fills them all
- ❌ Define tokens in DESIGN.md that don't map to `@theme` — keeps sync clean

---

## Quality Checklist

Before reporting `init` complete:

- [ ] All `{{placeholders}}` in the template are filled
- [ ] Every color pair passes WCAG AA (4.5:1 body, 3:1 large/interactive)
- [ ] Brand hue is a valid oklch chroma (0–0.4)
- [ ] Dark mode pairs exist for every light token
- [ ] §8 component specs cover button, input, card, modal at minimum
- [ ] §10 a11y contract is present and unchanged from template
- [ ] Changelog entry for v1.0.0 is added
- [ ] File is at `./DESIGN.md` (project root)

Before reporting `validate` complete:

- [ ] Report groups findings by severity
- [ ] Every finding includes file + line + rule ID
- [ ] CRITICAL findings block merge (flag clearly)
- [ ] Report ends with a suggested fix command

Before reporting `sync` complete:

- [ ] `@theme {}` block compiles (suggest user run build)
- [ ] No token from DESIGN.md is missing in `@theme`
- [ ] User-added tokens outside DESIGN.md are preserved
- [ ] Light/dark semantic bindings are in `@layer base`

---

## Example Interactions

### `init`

```
User: generate a design system for my new dashboard, stack is Next.js + Tailwind v4
Assistant: [detects stack, runs wizard]
  Q1: Project name? → "FinDash"
  Q2: Mood? → "technical, precise"
  Q3: Inspiration? → "Linear, Stripe"
  Q4: Anti-inspiration? → "no saas purple gradients"
  Q5: Primary hue? → "230 (deep blue)"
  ...
  [generates ./DESIGN.md v1.0.0]
  Next: run `design-md sync` to wire tokens into Tailwind.
```

### `validate`

```
User: check if my components match DESIGN.md
Assistant: [scans src/, parses DESIGN.md]
  🔴 CRITICAL (2)
  - src/components/Alert.tsx:14 — icon button missing aria-label (A11Y-01)
  - src/pages/checkout.tsx:88 — bg-[#ef4444] not a token (COLOR-01)
  🟡 WARNING (5) [...]
  🔵 SUGGESTION (3) [...]
  Run `autofix` to resolve 6 of 10 automatically.
```

### `sync`

```
User: sync my DESIGN.md tokens into Tailwind
Assistant: [parses DESIGN.md §3, finds src/styles/globals.css]
  Diff preview:
  + 22 color tokens added
  ~ 4 tokens updated
  - 0 tokens removed
  Proceed? (y/n)
```

### `extract`

```
User: extract a design-md from https://linear.app
Assistant: [fetches, analyzes]
  Draft at ./DESIGN.extracted.md with 7 {{REVIEW}} fields.
  Want me to walk through each?
```
