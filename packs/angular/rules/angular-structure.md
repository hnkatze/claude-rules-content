---
globs: ["**/angular.json", "**/src/app/**"]
description: Angular project folder structure conventions. Applied when working with Angular projects.
---

# Angular Folder Structure

## Standard Structure

```
project-root/
├── src/
│   ├── app/
│   │   ├── core/                    # Singleton services, guards, interceptors
│   │   │   ├── guards/
│   │   │   ├── interceptors/
│   │   │   ├── services/
│   │   │   └── index.ts
│   │   │
│   │   ├── shared/                  # Reusable components, pipes, directives
│   │   │   ├── components/
│   │   │   ├── directives/
│   │   │   ├── pipes/
│   │   │   └── index.ts
│   │   │
│   │   ├── features/                # Feature modules (lazy loaded)
│   │   │   ├── users/
│   │   │   │   ├── components/      # Feature-specific components
│   │   │   │   ├── pages/           # Routable page components
│   │   │   │   ├── services/        # Feature-specific services
│   │   │   │   ├── models/          # Interfaces, types, DTOs
│   │   │   │   └── routes.ts        # Feature routes
│   │   │   │
│   │   │   ├── products/
│   │   │   └── orders/
│   │   │
│   │   ├── layouts/                 # Layout components
│   │   │   ├── main-layout/
│   │   │   └── auth-layout/
│   │   │
│   │   ├── app.ts                   # Root component
│   │   ├── app.html
│   │   ├── app.config.ts            # App configuration
│   │   └── app.routes.ts            # Root routes
│   │
│   ├── assets/                      # Static assets
│   ├── environments/                # Environment configs
│   └── styles/                      # Global styles
│
├── angular.json
├── package.json
└── tsconfig.json
```

## Feature Module Structure

Each feature follows this internal structure:

```
features/users/
├── components/                      # Presentational components
│   ├── user-card/
│   │   ├── user-card.ts
│   │   ├── user-card.html
│   │   └── user-card.css
│   ├── user-form/
│   └── user-table/
│
├── pages/                           # Smart/container components (routable)
│   ├── user-list/
│   │   ├── user-list.ts
│   │   └── user-list.html
│   └── user-detail/
│
├── services/                        # Feature-specific services
│   └── user-data.ts
│
├── models/                          # Interfaces, types
│   ├── user.model.ts
│   └── user-filters.model.ts
│
└── routes.ts                        # Feature routes (lazy loaded)
```

## Folder Purposes

### `core/`
- Singleton services used across the app
- Guards (auth, role, etc.)
- HTTP interceptors
- App-wide utilities
- **Imported once in root**

### `shared/`
- Reusable UI components (buttons, modals, etc.)
- Custom directives
- Custom pipes
- **Imported by features as needed**

### `features/`
- Self-contained feature modules
- Lazy loaded for performance
- Each feature has its own components, services, models
- **Isolated, minimal cross-feature dependencies**

### `layouts/`
- Page layout components
- Header, sidebar, footer wrappers
- Used by router-outlet

## Naming Within Folders

| Folder | File Pattern | Class Pattern |
|--------|--------------|---------------|
| `components/` | `user-card.ts` | `UserCard` |
| `pages/` | `user-list.ts` | `UserList` |
| `services/` | `user-data.ts` | `UserDataClient` |
| `models/` | `user.model.ts` | `User` (interface) |
| `guards/` | `auth.guard.ts` | `authGuard` (function) |

## Route Organization

```typescript
// app.routes.ts
export const routes: Routes = [
  {
    path: '',
    component: MainLayout,
    children: [
      { path: '', loadComponent: () => import('./features/home').then(m => m.Home) },
      { path: 'users', loadChildren: () => import('./features/users/routes').then(m => m.USER_ROUTES) },
      { path: 'products', loadChildren: () => import('./features/products/routes').then(m => m.PRODUCT_ROUTES) }
    ]
  },
  {
    path: 'auth',
    component: AuthLayout,
    loadChildren: () => import('./features/auth/routes').then(m => m.AUTH_ROUTES)
  }
];
```

## Best Practices

1. **One component per file** - No multiple components in same file
2. **Feature isolation** - Features shouldn't import from other features
3. **Barrel exports** - Use `index.ts` for clean imports
4. **Flat when possible** - Don't nest more than 3-4 levels deep
5. **Colocation** - Keep related files together (component + template + styles)
