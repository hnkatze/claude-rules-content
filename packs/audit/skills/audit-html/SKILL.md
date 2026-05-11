---
name: audit-html
description: >
  Grouped markup audit: semantic HTML, accessibility (a11y), ARIA patterns, forms, keyboard navigation,
  screen reader support, heading structure, and landmark usage.
  Combines audit-a11y + semantic HTML + interactive patterns into one cohesive report.
  Trigger: Called by /audit orchestrator or standalone via /audit-html.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "2.0"
allowed-tools: Read, Glob, Grep, Bash, Agent
---

## When to Use

- Standalone: `/audit-html` on a project
- User asks "check my HTML", "semantic?", "accessibility?", "screen reader?", "keyboard nav?"
- Called by `/audit` as the markup group

---

## What This Covers

This is a **grouped audit** that combines all markup/HTML/a11y concerns:

| Area | Check IDs | Source |
|------|-----------|-------|
| Semantic HTML | A11Y-001 → A11Y-009 | audit-a11y |
| Images & Media | A11Y-020 → A11Y-026 | audit-a11y |
| Forms | A11Y-040 → A11Y-047 | audit-a11y |
| Interactive elements | A11Y-060 → A11Y-069 | audit-a11y |
| Keyboard navigation | A11Y-080 → A11Y-084 | audit-a11y |
| ARIA usage | A11Y-100 → A11Y-105 | audit-a11y |
| Color & visual | A11Y-120 → A11Y-125 | audit-a11y |
| Document structure | HTML-001 → HTML-012 | this skill (new) |
| SEO & meta | HTML-020 → HTML-028 | this skill (new) |
| Template patterns | HTML-040 → HTML-050 | this skill (new) |

---

## Additional Checks (HTML-*)

These checks are unique to audit-html and complement audit-a11y:

### Document Structure (HTML-001 → HTML-012)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| HTML-001 | `<!DOCTYPE html>` present | Missing doctype in root layout | ❌ Violation |
| HTML-002 | `<html lang="xx">` set | Missing `lang` attribute on html element | ❌ Violation |
| HTML-003 | `<meta charset>` present | Missing charset meta (should be UTF-8) | ❌ Violation |
| HTML-004 | `<meta viewport>` present | Missing viewport meta for responsive | ❌ Violation |
| HTML-005 | `<title>` per page | Pages without `<title>` or dynamic title | ⚠️ Warning |
| HTML-006 | Single `<main>` per page | Multiple `<main>` elements or zero | ❌ Violation |
| HTML-007 | `<header>` in layout | Layout without site `<header>` | ⚠️ Warning |
| HTML-008 | `<footer>` in layout | Layout without site `<footer>` | 💡 Suggestion |
| HTML-009 | `<nav>` for navigation | Navigation menus without `<nav>` wrapper | ⚠️ Warning |
| HTML-010 | Heading hierarchy per page | Page-level heading analysis (h1 → h2 → h3 flow) | ❌ Violation |
| HTML-011 | No `<div>` soup | Deeply nested `<div>` chains (5+ levels) without semantic elements | ⚠️ Warning |
| HTML-012 | Content sectioning | Long content without `<section>` or `<article>` to break it up | 💡 Suggestion |

### SEO & Meta (HTML-020 → HTML-028)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| HTML-020 | Meta description | Pages missing `<meta name="description">` | ⚠️ Warning |
| HTML-021 | Open Graph tags | Missing `og:title`, `og:description`, `og:image` | 💡 Suggestion |
| HTML-022 | Canonical URL | Missing `<link rel="canonical">` on pages | 💡 Suggestion |
| HTML-023 | Favicon present | Missing favicon link in head | ⚠️ Warning |
| HTML-024 | Structured data | No JSON-LD or structured data on content pages | 💡 Suggestion |
| HTML-025 | No duplicate ids | Same `id` attribute used multiple times on page | ❌ Violation |
| HTML-026 | Links have descriptive text | "Click here", "Read more", "Learn more" as sole link text | ⚠️ Warning |
| HTML-027 | External links have `rel` | External links without `rel="noopener noreferrer"` | ⚠️ Warning |
| HTML-028 | Images in `<figure>` when captioned | Images with caption text not wrapped in `<figure>` + `<figcaption>` | 💡 Suggestion |

### Template Patterns (HTML-040 → HTML-050)

| ID | Check | What to Find | Severity |
|----|-------|-------------|----------|
| HTML-040 | Empty elements | Elements with no content and no purpose (`<div></div>`, `<span></span>`) | ⚠️ Warning |
| HTML-041 | Inline event handlers | `onclick="..."`, `onsubmit="..."` in HTML (not framework bindings) | ❌ Violation |
| HTML-042 | No deprecated elements | `<center>`, `<font>`, `<marquee>`, `<blink>`, `<b>` (use `<strong>`) | ❌ Violation |
| HTML-043 | No deprecated attributes | `align`, `bgcolor`, `border`, `cellpadding`, `cellspacing`, `valign` | ❌ Violation |
| HTML-044 | Tables not used for layout | `<table>` without tabular data (layout table) | ❌ Violation |
| HTML-045 | `<table>` has `<thead>` and `<th>` | Data tables without proper header cells | ⚠️ Warning |
| HTML-046 | `<table>` has caption or `aria-label` | Data table without accessible name | ⚠️ Warning |
| HTML-047 | Lists for list content | 3+ similar sibling elements not using `<ul>` / `<ol>` | 💡 Suggestion |
| HTML-048 | `<time>` for dates | Date strings without `<time datetime="">` | 💡 Suggestion |
| HTML-049 | `<address>` for contact info | Contact info not wrapped in `<address>` | 💡 Suggestion |
| HTML-050 | `<abbr>` for abbreviations | Abbreviations without `<abbr title="">` | 💡 Suggestion |

---

## Procedure

### Step 1: Find Template Files

```
Glob: src/**/*.{html,tsx,jsx,astro,vue,svelte}
Also check: src/**/layout.*, src/**/page.*, src/**/*.component.html
Exclude: node_modules, dist, .next, .angular, *.spec.*, *.test.*
```

### Step 2: Analyze Document Structure

For each **layout/page** file (not components):
1. Check document-level elements (DOCTYPE, html lang, meta, title)
2. Map heading hierarchy across the page
3. Verify landmark elements (main, nav, header, footer)
4. Check for single `<main>` per page

### Step 3: Run Full A11Y Audit

Launch agent with `audit-a11y` skill for complete accessibility check:
- Semantic HTML
- Images & media
- Forms
- Interactive elements
- Keyboard navigation
- ARIA usage
- Color & visual

### Step 4: Run HTML-specific Checks

Scan all template files for:
1. **SEO & meta** — meta tags, OG, canonical, structured data
2. **Template patterns** — deprecated elements, empty elements, table usage
3. **Link quality** — descriptive text, rel attributes
4. **ID uniqueness** — no duplicate ids

### Step 5: Heading Map

Build a visual heading map per page/route:

```
/ (Home)
├── h1: "Welcome to AppName"
│   ├── h2: "Features"
│   │   ├── h3: "Speed"
│   │   └── h3: "Security"
│   ├── h2: "Pricing"
│   └── h2: "FAQ"

/users (User List)
├── h1: "Users"
│   ├── h2: "Active Users"
│   └── h2: "Inactive Users"
```

Flag any gaps, duplicates, or missing h1.

### Step 6: Landmark Map

Build a landmark element map per layout:

```
<body>
├── <header> (site header)
│   └── <nav> (main navigation)
├── <main>
│   ├── <section aria-label="Hero">
│   ├── <section aria-label="Features">
│   └── <section aria-label="CTA">
├── <aside> (sidebar) — optional
└── <footer> (site footer)
```

Flag missing landmarks.

### Step 7: Generate Grouped Report

---

## Output Format

```markdown
# 📝 HTML & Accessibility Audit — {Project Name}

**Framework**: {detected}
**Files scanned**: {N} templates
**Date**: {YYYY-MM-DD}

---

## Summary

| Area | ❌ | ⚠️ | 💡 | Status |
|------|---|---|---|--------|
| Document Structure | {n} | {n} | {n} | ✅/⚠️/❌ |
| Semantic HTML | {n} | {n} | {n} | ✅/⚠️/❌ |
| Accessibility | {n} | {n} | {n} | ✅/⚠️/❌ |
| Forms | {n} | {n} | {n} | ✅/⚠️/❌ |
| Keyboard & Focus | {n} | {n} | {n} | ✅/⚠️/❌ |
| SEO & Meta | {n} | {n} | {n} | ✅/⚠️/❌ |
| **Total** | **{n}** | **{n}** | **{n}** | |

---

## Heading Map

### / (Home)
```
h1: "App Name" ✅
├── h2: "Features" ✅
│   ├── h3: "Speed" ✅
│   └── h3: "Security" ✅
├── h2: "Pricing" ✅
└── h4: "FAQ" ❌ skipped h3!
```
- [ ] ❌ **HTML-010** `/src/pages/index.astro:45` — h4 "FAQ" skips h3 → use `<h3>`

### /users
```
h1: (missing) ❌
└── h2: "User List"
```
- [ ] ❌ **A11Y-005** `/src/pages/users/page.tsx` — No `<h1>` on page

---

## Landmark Map

### MainLayout
```
<body>
├── <header> ✅
│   └── <nav> ✅
├── <main> ✅
└── <footer> ✅
```
✅ All landmarks present.

---

## Document Structure
- [ ] ❌ **HTML-002** `src/app/layout.tsx:1` — `<html>` missing `lang` attribute → `<html lang="en">`
- [ ] ⚠️ **HTML-005** `src/pages/about.astro` — No `<title>` set

---

## Semantic HTML
- [ ] ❌ **A11Y-001** `src/components/Card.tsx:15` — `<div onClick>` → `<button>`
- [ ] ⚠️ **HTML-011** `src/components/Sidebar.tsx:8` — 6 nested `<div>` → use `<nav>`, `<section>`

---

## Forms & Inputs
- [ ] ❌ **A11Y-040** `src/components/SearchBar.tsx:5` — `<input>` without label
- [ ] ❌ **A11Y-047** `src/components/LoginForm.tsx:12` — Placeholder used as label
- [ ] ⚠️ **A11Y-043** `src/components/ContactForm.tsx:30` — Errors not linked with `aria-describedby`

---

## Interactive & Keyboard
- [ ] ❌ **A11Y-065** `src/components/Modal.tsx` — Modal without focus trap
- [ ] ⚠️ **A11Y-064** `src/components/Dropdown.tsx:8` — Missing `aria-expanded`
- [ ] ⚠️ **A11Y-080** `src/styles/global.css:5` — `outline: none` → add `focus-visible:ring-2`

---

## Images & Media
- [ ] ❌ **A11Y-020** `src/components/ProductCard.tsx:12` — `<img>` without `alt`
- [ ] ⚠️ **A11Y-022** `src/components/Avatar.tsx:5` — `alt="image"` → descriptive text

---

## ARIA
- [ ] ⚠️ **A11Y-100** `src/components/Button.tsx:3` — Redundant `role="button"` on `<button>`
- [ ] ⚠️ **A11Y-102** `src/components/Toast.tsx:8` — Dynamic content without `aria-live`

---

## SEO & Meta
- [ ] ⚠️ **HTML-020** `src/pages/about.astro` — Missing meta description
- [ ] 💡 **HTML-021** No Open Graph tags found on any page
- [ ] ⚠️ **HTML-026** `src/components/PostCard.tsx:20` — "Read more" link → add context: "Read more about {title}"

---

## Quick Fixes

> Run `/autofix --category html` to auto-fix safe violations.

1. ❌ Add `lang` attribute to `<html>` ({count})
2. ❌ Replace `<div onClick>` with `<button>` ({count})
3. ❌ Add `alt` to images ({count})
4. ❌ Add labels to form inputs ({count})
5. ⚠️ Add `aria-expanded` to toggleable elements ({count})
```

---

## Framework-Specific Notes

### Angular
- Check `.component.html` templates for semantic HTML
- `(click)` on `<div>` = A11Y-001 violation
- Check `routerLink` for proper `<a>` usage
- PrimeNG components handle much of ARIA internally — focus on custom code

### Next.js
- Check `layout.tsx` for document structure (html lang, meta)
- `<Head>` or metadata export for SEO
- `<Image>` component handles alt requirement
- Server Components can't have event handlers — client-only concern

### Astro
- Check `BaseLayout.astro` for document structure
- Frontmatter `title` prop for `<title>`
- `<Image>` from `astro:assets` for alt requirement
- Islands (`client:*`) for interactive element checks

---

## Notes

- **Component library elements are generally exempt**: PrimeNG dialogs, shadcn modals — they handle ARIA
- **Heading hierarchy is page-level**: Individual components may have `<h3>` that's correct in context
- **SEO checks are for pages only**: Components don't need meta tags
- **Duplicate IDs**: Check at page level (component might reuse id if only used once per page)
- **Link text**: "Read more" is ok if `aria-label` provides context: `aria-label="Read more about pricing"`
