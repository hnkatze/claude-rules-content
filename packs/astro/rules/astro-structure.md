---
globs: ["**/astro.config.*", "**/src/pages/**/*.astro", "**/src/components/**/*.astro"]
description: Astro project folder structure conventions. Applied when working with Astro projects.
---

# Astro Folder Structure

## Standard Structure

```
project-root/
├── src/
│   ├── pages/                       # File-based routing (REQUIRED)
│   │   ├── index.astro              # /
│   │   ├── about.astro              # /about
│   │   ├── blog/
│   │   │   ├── index.astro          # /blog
│   │   │   └── [slug].astro         # /blog/:slug
│   │   └── api/
│   │       └── users.ts             # API endpoint /api/users
│   │
│   ├── layouts/                     # Page layouts
│   │   ├── BaseLayout.astro
│   │   ├── BlogLayout.astro
│   │   └── DocsLayout.astro
│   │
│   ├── components/                  # Reusable components
│   │   ├── Header.astro
│   │   ├── Footer.astro
│   │   ├── Card.astro
│   │   ├── ui/                      # UI primitives
│   │   │   ├── Button.astro
│   │   │   └── Input.astro
│   │   └── react/                   # Framework components
│   │       └── Counter.tsx
│   │
│   ├── content/                     # Content collections
│   │   ├── config.ts                # Collection schemas
│   │   ├── blog/                    # Blog collection
│   │   │   ├── post-1.md
│   │   │   └── post-2.mdx
│   │   └── docs/                    # Docs collection
│   │       ├── getting-started.md
│   │       └── api-reference.md
│   │
│   ├── styles/                      # Global styles
│   │   ├── global.css
│   │   └── variables.css
│   │
│   ├── scripts/                     # Client-side scripts
│   │   └── analytics.ts
│   │
│   ├── lib/                         # Utilities
│   │   ├── utils.ts
│   │   └── api.ts
│   │
│   ├── data/                        # Static data (JSON, etc.)
│   │   └── navigation.json
│   │
│   └── types/                       # TypeScript types
│       └── index.ts
│
├── public/                          # Static assets (unprocessed)
│   ├── favicon.svg
│   ├── robots.txt
│   └── images/
│       └── logo.png
│
├── astro.config.mjs
├── tsconfig.json
└── package.json
```

## Key Directories

### `src/pages/` (Required)

File-based routing - structure matches URLs:

```
src/pages/
├── index.astro              # → /
├── about.astro              # → /about
├── contact.astro            # → /contact
│
├── blog/
│   ├── index.astro          # → /blog
│   ├── [slug].astro         # → /blog/:slug (dynamic)
│   └── [...path].astro      # → /blog/* (catch-all)
│
├── products/
│   └── [category]/
│       └── [id].astro       # → /products/:category/:id
│
└── api/
    ├── users.ts             # → /api/users (endpoint)
    └── posts/
        └── [id].ts          # → /api/posts/:id
```

### `src/layouts/`

Wrap pages with consistent structure:

```astro
---
// BaseLayout.astro
interface Props {
  title: string;
  description?: string;
}

const { title, description } = Astro.props;
---

<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width" />
    <title>{title}</title>
    {description && <meta name="description" content={description} />}
  </head>
  <body>
    <Header />
    <main>
      <slot />
    </main>
    <Footer />
  </body>
</html>
```

### `src/components/`

Reusable UI components:

```
components/
├── Header.astro             # Site header
├── Footer.astro             # Site footer
├── Card.astro               # Generic card
│
├── ui/                      # UI primitives
│   ├── Button.astro
│   ├── Badge.astro
│   └── Modal.astro
│
├── blog/                    # Blog-specific
│   ├── PostCard.astro
│   └── PostList.astro
│
└── islands/                 # Interactive (hydrated) components
    ├── Search.tsx           # React component
    └── ThemeToggle.vue      # Vue component
```

### `src/content/`

Content collections with type-safe schemas:

```typescript
// src/content/config.ts
import { defineCollection, z } from 'astro:content';

const blog = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    date: z.date(),
    author: z.string(),
    tags: z.array(z.string()).optional(),
    draft: z.boolean().default(false),
  }),
});

const docs = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    order: z.number(),
  }),
});

export const collections = { blog, docs };
```

### `public/`

Static assets served as-is (no processing):

```
public/
├── favicon.svg              # → /favicon.svg
├── robots.txt               # → /robots.txt
├── images/
│   └── og-image.png         # → /images/og-image.png
└── fonts/
    └── custom.woff2         # → /fonts/custom.woff2
```

## File Naming

| Type | Convention | Example |
|------|------------|---------|
| Pages | kebab-case | `about-us.astro` |
| Layouts | PascalCase | `BaseLayout.astro` |
| Components | PascalCase | `BlogCard.astro` |
| Collections | kebab-case | `my-post.md` |
| Utils | camelCase | `formatDate.ts` |

## Dynamic Routes

```
// [slug].astro - Single dynamic segment
src/pages/blog/[slug].astro

// [...path].astro - Catch-all route
src/pages/docs/[...path].astro

// [category]/[id].astro - Multiple segments
src/pages/products/[category]/[id].astro
```

## API Endpoints

```typescript
// src/pages/api/users.ts
import type { APIRoute } from 'astro';

export const GET: APIRoute = async ({ request }) => {
  const users = await getUsers();
  return new Response(JSON.stringify(users), {
    headers: { 'Content-Type': 'application/json' }
  });
};

export const POST: APIRoute = async ({ request }) => {
  const data = await request.json();
  // Create user...
  return new Response(JSON.stringify({ success: true }));
};
```

## Islands Architecture

Keep interactive components separate:

```
components/
├── static/                  # No JS shipped
│   ├── Header.astro
│   └── Footer.astro
│
└── islands/                 # Hydrated (JS shipped)
    ├── Search.tsx           # client:load
    ├── Counter.tsx          # client:visible
    └── ThemeToggle.tsx      # client:idle
```

Usage in Astro:

```astro
---
import Search from '../components/islands/Search.tsx';
import Counter from '../components/islands/Counter.tsx';
---

<!-- Hydrates on page load -->
<Search client:load />

<!-- Hydrates when visible -->
<Counter client:visible />

<!-- Hydrates when browser is idle -->
<ThemeToggle client:idle />
```

## Best Practices

1. **Server-first** - Default to static/server rendering
2. **Islands for interactivity** - Only hydrate what needs it
3. **Content collections** - Use for structured content (blogs, docs)
4. **Colocation** - Keep component styles/scripts together
5. **Public for static** - Unprocessed assets in `public/`
6. **src for code** - All processed code in `src/`

Sources:
- [Astro Project Structure](https://docs.astro.build/en/basics/project-structure/)
- [Astro File Organization Guide](https://tillitsdone.com/blogs/astro-js-file-organization-guide/)
