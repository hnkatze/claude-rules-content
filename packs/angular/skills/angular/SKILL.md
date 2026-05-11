---
name: angular
description: Complete Angular development guide covering modern APIs, naming conventions, components, services, state management, and best practices. Use when working with any Angular project.
---

# Angular Development Guide

Comprehensive guide for Angular development following the latest best practices and conventions.

## Naming Conventions (Style Guide 2025)

### File Naming

| Type | File Name | Example |
|------|-----------|---------|
| Component | `kebab-case.ts` | `user-profile.ts` |
| Service | `kebab-case.ts` | `user-data.ts` |
| Directive | `kebab-case.ts` | `highlight.ts` |
| Pipe | `kebab-case.pipe.ts` | `currency-format.pipe.ts` |
| Module | `kebab-case.module.ts` | `user.module.ts` |
| Guard | `kebab-case.guard.ts` | `auth.guard.ts` |
| Interceptor | `kebab-case.interceptor.ts` | `auth.interceptor.ts` |
| Model/Interface | `kebab-case.model.ts` | `user.model.ts` |
| Test | `kebab-case.spec.ts` | `user-profile.spec.ts` |

### Class Naming

| Type | Convention | Example |
|------|------------|---------|
| Component | Descriptive name | `UserProfile`, `UserCard`, `UserPage` |
| Service | Descriptive behavior | `UserDataClient`, `AuthManager`, `CartStorage` |
| Directive | Descriptive action | `Highlight`, `AutoFocus`, `LazyLoad` |
| Pipe | Keep `Pipe` suffix | `CurrencyFormatPipe`, `DateAgoPipe` |
| Module | Keep `Module` suffix | `UserModule`, `SharedModule` |
| Guard | Descriptive + `Guard` | `AuthGuard`, `RoleGuard` |

### Selector Naming

```typescript
// Components: kebab-case with prefix
selector: 'app-user-profile'

// Directives: camelCase with prefix
selector: '[appHighlight]'
```

## Component Patterns

### Modern Component Structure

```typescript
import { Component, ChangeDetectionStrategy, input, output, computed, signal } from '@angular/core';

@Component({
  selector: 'app-user-card',
  templateUrl: './user-card.html',
  styleUrl: './user-card.css',
  changeDetection: ChangeDetectionStrategy.OnPush,
  host: {
    'class': 'block',
    '[class.active]': 'isActive()',
    '(click)': 'handleClick()'
  }
})
export class UserCard {
  // Inputs - use readonly
  readonly user = input.required<User>();
  readonly showActions = input(true);

  // Outputs
  readonly selected = output<User>();
  readonly deleted = output<string>();

  // Local state
  protected readonly isExpanded = signal(false);

  // Derived state
  protected readonly displayName = computed(() =>
    `${this.user().firstName} ${this.user().lastName}`
  );

  // Methods
  protected toggle(): void {
    this.isExpanded.update(v => !v);
  }

  protected select(): void {
    this.selected.emit(this.user());
  }
}
```

### Template Syntax

```html
<!-- Control Flow (NOT *ngIf, *ngFor) -->
@if (isLoading()) {
  <app-spinner />
} @else if (error()) {
  <app-error [message]="error()" />
} @else {
  <div class="content">
    @for (item of items(); track item.id) {
      <app-item [data]="item" />
    } @empty {
      <p>No items found</p>
    }
  </div>
}

<!-- Switch -->
@switch (status()) {
  @case ('pending') { <span class="badge-yellow">Pending</span> }
  @case ('approved') { <span class="badge-green">Approved</span> }
  @default { <span class="badge-gray">Unknown</span> }
}

<!-- Class and Style bindings (NOT ngClass, ngStyle) -->
<div
  [class.active]="isActive()"
  [class.disabled]="isDisabled()"
  [style.color]="textColor()"
  [style.fontSize.px]="fontSize()">
</div>

<!-- Defer for lazy loading -->
@defer (on viewport) {
  <app-heavy-component />
} @loading {
  <app-skeleton />
} @error {
  <p>Failed to load</p>
}
```

## Service Patterns

### Modern Service Structure

```typescript
import { Injectable, inject, signal, computed } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { toSignal } from '@angular/core/rxjs-interop';

@Injectable({ providedIn: 'root' })
export class UserDataClient {
  private readonly http = inject(HttpClient);

  // State
  private readonly usersState = signal<User[]>([]);
  private readonly loadingState = signal(false);
  private readonly errorState = signal<string | null>(null);

  // Public readonly signals
  readonly users = this.usersState.asReadonly();
  readonly loading = this.loadingState.asReadonly();
  readonly error = this.errorState.asReadonly();

  // Computed
  readonly activeUsers = computed(() =>
    this.usersState().filter(u => u.isActive)
  );

  async loadUsers(): Promise<void> {
    this.loadingState.set(true);
    this.errorState.set(null);

    try {
      const users = await firstValueFrom(
        this.http.get<User[]>('/api/users')
      );
      this.usersState.set(users);
    } catch (error) {
      this.errorState.set('Failed to load users');
    } finally {
      this.loadingState.set(false);
    }
  }

  async createUser(data: CreateUserDto): Promise<User> {
    const user = await firstValueFrom(
      this.http.post<User>('/api/users', data)
    );
    this.usersState.update(users => [...users, user]);
    return user;
  }
}
```

## State Management with Signals

### Local Component State

```typescript
// Simple state
readonly count = signal(0);

// Update state
this.count.set(5);
this.count.update(n => n + 1);

// Derived state
readonly doubled = computed(() => this.count() * 2);
readonly isEven = computed(() => this.count() % 2 === 0);
```

### Effects for Side Effects

```typescript
import { effect, inject, DestroyRef } from '@angular/core';

export class UserPage {
  private readonly destroyRef = inject(DestroyRef);

  constructor() {
    // Auto-cleanup effect
    effect(() => {
      console.log('User changed:', this.selectedUser());
      // Side effect logic here
    });
  }
}
```

## Dependency Injection

### Always use inject()

```typescript
// ✅ Good
export class UserCard {
  private readonly userService = inject(UserDataClient);
  private readonly router = inject(Router);
  private readonly destroyRef = inject(DestroyRef);
}

// ❌ Bad - constructor injection
export class UserCard {
  constructor(
    private userService: UserDataClient,
    private router: Router
  ) {}
}
```

## Forms

### Reactive Forms with Signals

```typescript
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';

export class UserForm {
  private readonly fb = inject(FormBuilder);

  readonly form = this.fb.group({
    name: ['', [Validators.required, Validators.minLength(2)]],
    email: ['', [Validators.required, Validators.email]],
    role: ['user', Validators.required]
  });

  readonly isValid = toSignal(
    this.form.statusChanges.pipe(map(() => this.form.valid)),
    { initialValue: false }
  );

  submit(): void {
    if (this.form.valid) {
      const data = this.form.getRawValue();
      // Submit logic
    }
  }
}
```

## Routing

### Lazy Loading with Standalone

```typescript
// app.routes.ts
export const routes: Routes = [
  {
    path: '',
    loadComponent: () => import('./home').then(m => m.HomePage)
  },
  {
    path: 'users',
    loadChildren: () => import('./users/routes').then(m => m.USER_ROUTES)
  },
  {
    path: '**',
    loadComponent: () => import('./not-found').then(m => m.NotFoundPage)
  }
];

// users/routes.ts
export const USER_ROUTES: Routes = [
  { path: '', loadComponent: () => import('./user-list').then(m => m.UserList) },
  { path: ':id', loadComponent: () => import('./user-detail').then(m => m.UserDetail) }
];
```

### Functional Guards

```typescript
// auth.guard.ts
export const authGuard: CanActivateFn = (route, state) => {
  const auth = inject(AuthService);
  const router = inject(Router);

  if (auth.isAuthenticated()) {
    return true;
  }

  return router.createUrlTree(['/login'], {
    queryParams: { returnUrl: state.url }
  });
};

// Usage in routes
{
  path: 'admin',
  canActivate: [authGuard],
  loadComponent: () => import('./admin').then(m => m.AdminPage)
}
```

## Host Bindings

### Use host object (NOT decorators)

```typescript
// ✅ Good
@Component({
  selector: 'app-button',
  host: {
    'class': 'btn',
    '[class.btn-primary]': 'primary()',
    '[class.btn-disabled]': 'disabled()',
    '[attr.aria-disabled]': 'disabled()',
    '[attr.tabindex]': 'disabled() ? -1 : 0',
    '(click)': 'handleClick($event)',
    '(keydown.enter)': 'handleClick($event)'
  }
})

// ❌ Bad - decorators
@HostBinding('class.btn-primary') get isPrimary() { ... }
@HostListener('click') onClick() { ... }
```

## Images

### Use NgOptimizedImage

```typescript
import { NgOptimizedImage } from '@angular/common';

@Component({
  imports: [NgOptimizedImage],
  template: `
    <img
      ngSrc="/assets/hero.jpg"
      width="800"
      height="400"
      priority
      alt="Hero image" />
  `
})
```

## Testing

### Component Testing

```typescript
describe('UserCard', () => {
  it('should display user name', async () => {
    const { fixture } = await render(UserCard, {
      inputs: { user: mockUser }
    });

    expect(fixture.nativeElement.textContent).toContain(mockUser.name);
  });

  it('should emit selected on click', async () => {
    const selectedSpy = jest.fn();
    const { fixture } = await render(UserCard, {
      inputs: { user: mockUser },
      on: { selected: selectedSpy }
    });

    fixture.nativeElement.querySelector('button').click();
    expect(selectedSpy).toHaveBeenCalledWith(mockUser);
  });
});
```

## Best Practices Summary

### Do's ✅
- Use standalone components (default, don't set `standalone: true`)
- Use `input()`, `output()` functions
- Use `inject()` for DI
- Use signals for state
- Use `computed()` for derived state
- Use `@if`, `@for`, `@switch` control flow
- Use `[class.x]` and `[style.x]` bindings
- Use `host` object for host bindings
- Use `OnPush` change detection
- Use `NgOptimizedImage` for images
- Use functional guards and resolvers

### Don'ts ❌
- Don't use `*ngIf`, `*ngFor`, `*ngSwitch`
- Don't use `ngClass`, `ngStyle`
- Don't use `@Input()`, `@Output()` decorators
- Don't use `@HostBinding`, `@HostListener`
- Don't use constructor injection
- Don't use `mutate()` on signals
- Don't set `standalone: true` (it's default)
- Don't use NgModules for new code
