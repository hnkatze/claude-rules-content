---
name: readme
description: >
  Generates professional README.md files following best practices and conventions.
  Trigger: When user asks to create a README, document a project, or write project documentation.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
allowed-tools: Read, Write, Edit, Glob, Grep, Bash
---

## When to Use

- User asks to create or update a README
- New project needs documentation
- Existing README is missing sections or outdated
- User says "document this project", "create a readme", "write docs"

---

## Core Principles

1. **Scan first, write second** — always analyze the project before writing
2. **Accurate over impressive** — only document what actually exists
3. **User-first** — answer: "What does a new developer need to get started?"
4. **Concise** — no filler, no walls of text, every section earns its place
5. **Maintain** — structure for easy updates, not a one-time artifact

---

## Process

### Step 1: Analyze the Project

Read these files to understand the project:

```
package.json          → name, description, scripts, deps, engines
tsconfig.json         → TypeScript config
angular.json          → Angular workspace config
next.config.*         → Next.js config
astro.config.*        → Astro config
.env.example          → Required environment variables
docker-compose.yml    → Docker setup
README.md             → Existing readme (if updating)
LICENSE               → License type
```

Scan directories:
```
src/                  → Project structure
src/app/features/     → Feature list (Angular)
src/app/              → Route structure (Next.js)
src/pages/            → Page routes (Astro)
.github/workflows/    → CI/CD pipelines
docs/                 → Existing documentation
```

### Step 2: Determine Sections

Based on project type, include relevant sections. Not every project needs every section.

### Step 3: Write the README

Follow the template and conventions below.

---

## README Template

```markdown
# Project Name

Brief one-liner description of what this project does and who it's for.

![Badge](https://img.shields.io/badge/...) <!-- Only if relevant: build status, version, license -->

## Overview

2-3 sentences expanding on what the project does. Answer:
- What problem does it solve?
- Who is the target user?
- What makes it different? (optional)

## Tech Stack

| Category | Technology |
|----------|-----------|
| Framework | Angular 19 / Next.js 15 / Astro 5 |
| Language | TypeScript 5.x |
| Styling | Tailwind CSS 4.x |
| UI Library | PrimeNG / shadcn/ui |
| State | Signals / Zustand / ... |
| Backend | Node.js / NestJS / ... |
| Database | PostgreSQL / MongoDB / ... |
| Auth | ... |

## Prerequisites

- Node.js >= {version} (check `engines` in package.json)
- npm >= {version}
- {Other requirements: Docker, database, API keys, etc.}

## Getting Started

### 1. Clone the repository

```bash
git clone {repo-url}
cd {project-name}
```

### 2. Install dependencies

```bash
npm install
```

### 3. Environment setup

```bash
cp .env.example .env
```

Edit `.env` and fill in:

| Variable | Description | Required |
|----------|-------------|----------|
| `DATABASE_URL` | PostgreSQL connection string | Yes |
| `API_KEY` | Third-party API key | Yes |
| `...` | ... | ... |

### 4. Run the development server

```bash
npm run dev       # or ng serve, npm start, etc.
```

Open [http://localhost:{port}](http://localhost:{port})

## Project Structure

```
src/
├── app/
│   ├── core/           # Singleton services, guards, interceptors
│   ├── shared/         # Reusable components, pipes, directives
│   ├── features/       # Feature modules
│   │   ├── users/      # User management
│   │   ├── products/   # Product catalog
│   │   └── ...
│   └── layouts/        # Page layouts
├── assets/             # Static assets
├── environments/       # Environment configs
└── styles/             # Global styles
```

> Adapt to actual project structure. Only show 2-3 levels deep.

## Available Scripts

| Script | Description |
|--------|-------------|
| `npm run dev` | Start development server |
| `npm run build` | Build for production |
| `npm run test` | Run unit tests |
| `npm run lint` | Lint code |
| `npm run e2e` | Run end-to-end tests |

> Only list scripts that actually exist in package.json.

## Features

- ✅ Feature one — brief description
- ✅ Feature two — brief description
- 🚧 Feature in progress — brief description
- 📋 Planned feature — brief description

## API Reference

> Only if the project exposes an API. Brief summary with link to full docs.

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/users` | List all users |
| POST | `/api/users` | Create a user |
| ... | ... | ... |

## Deployment

Brief deployment instructions:

```bash
npm run build
# Deploy to {platform}
```

> Or link to deployment docs if complex.

## Contributing

1. Fork the repository
2. Create your branch: `git checkout -b feat/my-feature`
3. Commit your changes: `git commit -m "feat(scope): add feature"`
4. Push to the branch: `git push origin feat/my-feature`
5. Open a Pull Request

> Mention coding standards, branch naming, commit conventions if relevant.

## License

[MIT](LICENSE) — or whatever license exists.
```

---

## Section Decision Matrix

| Section | When to include |
|---------|----------------|
| **Overview** | Always |
| **Tech Stack** | Always |
| **Prerequisites** | Always |
| **Getting Started** | Always |
| **Project Structure** | Projects with > 5 source files |
| **Available Scripts** | Always (if package.json has scripts) |
| **Features** | Product-facing projects |
| **API Reference** | Projects with API endpoints |
| **Deployment** | If deployment steps exist |
| **Contributing** | Open source or team projects |
| **License** | If LICENSE file exists |
| **Screenshots** | UI-heavy projects (add placeholder) |
| **Architecture** | Complex projects with multiple services |
| **FAQ / Troubleshooting** | If common issues are known |

---

## Conventions & Best Practices

### Structure
- Start with the project name as H1 — only one H1 in the entire file
- Use H2 (`##`) for main sections, H3 (`###`) for subsections
- Keep a logical flow: What → How to setup → How it works → How to contribute

### Writing Style
- Use **present tense** ("Runs the server" not "Will run the server")
- Use **imperative mood** for instructions ("Clone the repo" not "You should clone")
- Be **concise** — every sentence should add value
- Use **active voice** ("The server handles requests" not "Requests are handled")
- English only (even if the project is in Spanish)

### Formatting
- Use tables for structured data (env vars, scripts, API endpoints)
- Use code blocks with language hints (```bash, ```typescript)
- Use relative links for internal references (`./docs/api.md`)
- Use badges sparingly — only build status, version, license
- Use collapsible sections (`<details>`) for lengthy optional content

### Code Examples
- Every code block should be **copy-pasteable** — no placeholders like `{your-value}` without explanation
- Include the expected output if it helps understanding
- Keep examples minimal — show the happy path first

### What NOT to Include
- ❌ Auto-generated boilerplate that adds no value
- ❌ Badges that aren't maintained (broken badge links)
- ❌ Duplicated information from other docs
- ❌ Implementation details that change frequently
- ❌ Internal/private information (credentials, internal URLs)
- ❌ Excessive emojis (keep to feature lists and status indicators)
- ❌ Table of contents for READMEs under 200 lines

### Maintenance Tips
- Add a `<!-- Last updated: YYYY-MM-DD -->` comment at the top
- Reference docs/ for detailed documentation instead of bloating README
- Keep Getting Started to < 5 steps
- Update scripts table whenever package.json changes

---

## Updating an Existing README

When updating (not creating from scratch):

1. Read the existing README first
2. Identify what's **missing** (compare against template sections)
3. Identify what's **outdated** (compare against actual project state)
4. Identify what's **incorrect** (scripts that don't exist, wrong versions)
5. Propose changes to the user before rewriting
6. Preserve any custom sections the user added
7. Don't remove content without reason — suggest instead

---

## Framework-Specific Additions

### Angular
- Include `ng` CLI commands if relevant
- Mention Angular version and update status
- Reference standalone components if applicable

### Next.js
- Clarify which router is used (App Router / Pages Router)
- Mention server vs client component strategy
- Include middleware info if exists

### Astro
- Mention SSG vs SSR mode
- List integrations (React, Vue, etc.)
- Document content collections if used

---

## Quality Checklist

Before delivering the README:

- [ ] Project name and description are accurate
- [ ] All listed scripts actually exist in package.json
- [ ] All env variables match .env.example
- [ ] Getting started steps actually work (mentally trace them)
- [ ] No placeholder text left (`{your-value}`, `TODO`, `...`)
- [ ] No broken links
- [ ] Structure reflects actual project directories
- [ ] Tech stack versions are current
- [ ] No sensitive information exposed
- [ ] Single H1, logical heading hierarchy
- [ ] Code blocks have language hints
- [ ] Tables are properly formatted
