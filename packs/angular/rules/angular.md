---
globs: ["**/*.ts", "**/*.html"]
description: Angular development rules and conventions. Applied to all TypeScript and HTML files in Angular projects.
---

# Angular Development Rules

## Naming Conventions (Style Guide 2025)

### Files
- Use kebab-case: `user-profile.ts`, `user-data.ts`
- Components: `name.ts` (NOT `name.component.ts`)
- Services: `name.ts` (NOT `name.service.ts`)
- Pipes: `name.pipe.ts` (keep .pipe suffix)
- Modules: `name.module.ts` (keep .module suffix)

### Classes
- Components: Descriptive (`UserProfile`, `UserCard`, `UserPage`)
- Services: Descriptive behavior (`UserDataClient`, `AuthManager`)
- Pipes: Keep `Pipe` suffix (`DateFormatPipe`)
- Modules: Keep `Module` suffix (`UserModule`)

## Component Rules

```typescript
@Component({
  selector: 'app-component-name',
  templateUrl: './component-name.html',
  styleUrl: './component-name.css',
  changeDetection: ChangeDetectionStrategy.OnPush,  // REQUIRED
  host: { /* host bindings here */ }
})
export class ComponentName {
  // Inputs with readonly
  readonly data = input.required<Data>();
  readonly optional = input(defaultValue);

  // Outputs
  readonly action = output<Type>();

  // State with signals
  protected readonly state = signal(initialValue);

  // Derived state
  protected readonly derived = computed(() => this.state() * 2);

  // Inject dependencies
  private readonly service = inject(ServiceName);
}
```

## MUST Use

- `input()`, `output()` functions (NOT decorators)
- `inject()` function (NOT constructor injection)
- `signal()`, `computed()`, `effect()` for state
- `@if`, `@for`, `@switch` control flow
- `[class.x]`, `[style.x]` bindings
- `host` object for host bindings
- `OnPush` change detection
- `NgOptimizedImage` for images
- Standalone components (default)

## MUST NOT Use

- `@Input()`, `@Output()` decorators
- `@HostBinding()`, `@HostListener()` decorators
- Constructor injection
- `*ngIf`, `*ngFor`, `*ngSwitch` directives
- `ngClass`, `ngStyle` directives
- `mutate()` on signals (use `set()` or `update()`)
- `standalone: true` in decorator (it's default)

## Template Syntax

```html
<!-- Control flow -->
@if (condition()) {
  <content />
} @else {
  <fallback />
}

@for (item of items(); track item.id) {
  <item />
} @empty {
  <empty-state />
}

@switch (status()) {
  @case ('a') { <a /> }
  @case ('b') { <b /> }
  @default { <default /> }
}

<!-- Bindings -->
<div [class.active]="isActive()" [style.color]="color()">
```

## Services

```typescript
@Injectable({ providedIn: 'root' })
export class DataClient {
  private readonly http = inject(HttpClient);
  private readonly state = signal<Data[]>([]);

  readonly data = this.state.asReadonly();
}
```

## Routing

```typescript
// Lazy loading
{
  path: 'feature',
  loadComponent: () => import('./feature').then(m => m.Feature),
  canActivate: [authGuard]  // Functional guards
}
```
