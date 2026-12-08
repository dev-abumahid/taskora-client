# Web + Mobile Guidelines — Same Repo

## Core Principle

> One codebase. One branch. Shared logic. Separate UI.

| Shared ✅ | Separate per platform ✅ |
|---|---|
| Models | `view/mobile/` UI files |
| ViewModels | `view/web/` UI files |
| API client | `mobile_router.dart` |
| Storage | `web_router.dart` |
| Validators | `MobileShell` (bottom nav) |
| Route names | `WebShell` (sidebar) |

---

## 1. Platform Bootstrap

`main.dart` is the **only place** that checks the platform:

```dart
void main() {
  runApp(kIsWeb ? const WebApp() : const MobileApp());
}
```

- `MobileApp` → `mobile_router.dart` → `MobileShell` (bottom nav bar)
- `WebApp`    → `web_router.dart`   → `WebShell` (sidebar layout)

> **Rule:** Never use `kIsWeb` inside a ViewModel or feature View. Only `main.dart`.

---

## 2. Routing

### Two Separate Routers — Same Route Names

```
routing/
 ├── route_names.dart    ← single source of truth for all paths
 ├── mobile_router.dart  ← GoRouter for mobile (stack + ShellRoute)
 └── web_router.dart     ← GoRouter for web (URL-based + ShellRoute)
```

### Mobile Router Pattern
```dart
// Stack navigation + bottom nav via ShellRoute
ShellRoute(
  builder: (ctx, state, child) => MobileShell(child: child),
  routes: [
    GoRoute(path: RouteNames.seekerHome,      builder: (_, __) => SeekerHomeScreen()),
    GoRoute(path: RouteNames.browseProviders, builder: (_, __) => BrowseProvidersScreen()),
    GoRoute(path: RouteNames.chat,            builder: (_, __) => ChatScreen()),
  ],
),
```

### Web Router Pattern
```dart
// URL-based nav + sidebar via ShellRoute
ShellRoute(
  builder: (ctx, state, child) => WebShell(child: child),
  routes: [
    GoRoute(path: RouteNames.seekerHome,     builder: (_, __) => SeekerHomePage()),
    GoRoute(path: RouteNames.adminDashboard, builder: (_, __) => AdminDashboardPage()),
    GoRoute(path: RouteNames.chat,           builder: (_, __) => ChatPage()),
  ],
),
```

### Auth Guard (shared by both routers)
```dart
String? _authGuard(BuildContext context, GoRouterState state) {
  final isLoggedIn = StorageService.isLoggedIn();
  final role = StorageService.getUserRole();

  if (!isLoggedIn) return RouteNames.login;
  if (state.uri.path.startsWith('/admin') && role != 'admin')
    return RouteNames.seekerHome;

  return null; // allow
}
```

---

## 3. State Management — Riverpod

### Setup in `main.dart`
```dart
void main() {
  runApp(
    const ProviderScope(   // ← Riverpod root — wraps entire app
      child: RootApp(),
    ),
  );
}
```

### Defining a Provider (in ViewModel file)
```dart
// features/auth/viewmodel/auth_viewmodel.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'auth_viewmodel.g.dart';

@riverpod
class AuthViewModel extends _$AuthViewModel {
  @override
  AuthState build() => AuthState.idle;

  Future<bool> login(String email, String password) async {
    state = AuthState.loading;
    // ... API call ...
    state = AuthState.success;
    return true;
  }
}
```

### Generate the boilerplate
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Consuming in Views
```dart
// View must extend ConsumerWidget (not StatelessWidget)
class LoginScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);
    final vm = ref.read(authViewModelProvider.notifier);

    return ElevatedButton(
      onPressed: () => vm.login(email, password),
      child: authState == AuthState.loading
          ? const CircularProgressIndicator()
          : const Text('Sign In'),
    );
  }
}
```

### ViewModel Rules
- Extends `_$FeatureViewModel` (generated) — no Flutter imports
- Never call `context.go()` inside ViewModel — navigation in View
- Use `ref.read(otherProvider)` to access other providers

---

## 4. View File Naming Convention

```
✅ Correct
view/mobile/login_screen.dart      (Screen suffix = mobile)
view/web/login_page.dart           (Page suffix = web)
viewmodel/auth_viewmodel.dart      (No platform suffix on VMs)
model/user_model.dart

❌ Wrong
viewmodel/login_vm_mobile.dart     (VMs are never platform-split)
features/auth_mobile.dart          (not scoped into feature)
```

---

## 4b. AppDimens — Always Use Variables for Numbers

Never hardcode spacing, padding, radius, or font sizes:

```dart
// ❌ Wrong
padding: EdgeInsets.all(16)
borderRadius: BorderRadius.circular(12)
fontSize: 14

// ✅ Correct
padding: EdgeInsets.all(AppDimens.md)
borderRadius: BorderRadius.circular(AppDimens.radiusLg)
fontSize: AppDimens.fontMd
```

| Category | Variable examples |
|---|---|
| **Spacing** | `AppDimens.xs` (4), `sm` (8), `md` (16), `lg` (24), `xl` (32) |
| **Border radius** | `radiusSm` (4), `radiusMd` (8), `radiusLg` (12), `radiusXl` (16) |
| **Font sizes** | `fontSm` (12), `fontMd` (14), `fontLg` (16), `fontXl` (18) |
| **Icon sizes** | `iconSm` (16), `iconMd` (20), `iconLg` (24) |
| **Components** | `buttonHeight` (48), `sidebarWidth` (220), `screenHPadding` (20) |

---

## 5. When to Split vs When to Use `kIsWeb` Inline

| Situation | Decision |
|---|---|
| Different layout structure (column vs grid) | ✅ Separate `mobile/` + `web/` files |
| Different navigation (push vs sidebar) | ✅ Separate files |
| Different number of columns | ✅ Separate files |
| Only padding or font-size difference | ⚠️ `kIsWeb` inline OK |
| Same UI, slightly larger on web | ⚠️ `kIsWeb` inline OK |

---

## 6. Shared Widgets Rule

`shared/widgets/` only for components used in **both** platforms:

```
✅ In shared/widgets/
primary_button.dart         ← used in all auth screens
custom_text_field.dart      ← used in all forms
app_loader.dart             ← used everywhere

❌ NOT in shared/widgets/
provider_bid_card.dart      ← feature-specific
admin_stat_tile.dart        ← feature-specific
task_stepper.dart           ← feature-specific
```

Feature-specific widgets go inside the feature:
```
features/seeker/post_task/view/mobile/widgets/step_one_widget.dart
```

---

## 7. Handling Growing Complexity

### Phase 1 — Small (current)
- One `@riverpod` class per feature
- Riverpod auto-disposes when the route is removed from the stack

### Phase 2 — Medium (large feature with many sub-screens)
- Split into sub-ViewModels per sub-feature
- Add a shell ViewModel for shared tab/nav state:
  ```
  seeker/shared/viewmodel/seeker_shell_viewmodel.dart
  ```
- Access between ViewModels via `ref.read(otherProvider)`

### Phase 3 — Large (data shared across 5+ features)
- Use `@Riverpod(keepAlive: true)` to keep provider alive globally
- Use `ref.watch` with selective rebuilds:
  ```dart
  // Only rebuilds when unreadCount changes
  final count = ref.watch(
    notificationViewModelProvider.select((s) => s.unreadCount),
  );
  ```

### Phase 4 — Very Large Team
- Split into sub-packages (`packages/` monorepo)
- Each package exposes its own Riverpod providers
- Core providers (auth, dio, storage) live in `core/di/providers.dart`

---

## 8. Quick Reference

| Question | Answer |
|---|---|
| Where do I check platform? | `main.dart` only |
| Can a ViewModel use `kIsWeb`? | ❌ Never |
| Can a View import another feature's VM? | ❌ No — use shared global provider |
| Where do route paths live? | `route_names.dart` only |
| Where do I store auth token? | `StorageService` only |
| How to pass data between screens? | `GoRouterState.extra` or shared VM |
