# Project Structure — Service Marketplace AU (Flutter MVVM)

## Architecture: Feature-Based MVVM

```
lib/
├── main.dart                        # kIsWeb → MobileApp or WebApp
│
├── app/
│   ├── mobile_app.dart              # Mobile entry
│   ├── web_app.dart                 # Web entry
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_dimens.dart          # Spacing, padding, radius, font sizes
│   └── constants/
│       └── app_constants.dart
│
├── core/
│   ├── network/
│   │   ├── api_client.dart          # Dio + Auth interceptor
│   │   └── endpoints.dart           # All API paths
│   ├── services/
│   │   └── storage_service.dart     # SharedPreferences wrapper
│   └── utils/
│       ├── validators.dart
│       └── extensions.dart
│
├── shared/
│   ├── widgets/
│   │   ├── primary_button.dart
│   │   ├── custom_text_field.dart
│   │   └── app_loader.dart
│   └── layouts/
│       ├── mobile_shell.dart        # Bottom nav bar
│       └── web_shell.dart           # Sidebar nav
│
├── routing/
│   ├── route_names.dart             # All route paths (single source of truth)
│   ├── mobile_router.dart           # GoRouter for mobile  ← TODO
│   └── web_router.dart              # GoRouter for web     ← TODO
│
└── features/
    ├── auth/
    │   ├── model/
    │   ├── viewmodel/
    │   └── view/
    │       ├── mobile/
    │       └── web/
    │
    ├── landing/
    │   ├── model/
    │   ├── viewmodel/
    │   └── view/
    │       ├── mobile/
    │       └── web/
    │
    ├── seeker/
    │   ├── post_task/
    │   │   ├── model/
    │   │   ├── viewmodel/
    │   │   └── view/ → mobile/ + web/
    │   ├── browse_providers/
    │   │   └── ...
    │   ├── posted_tasks/
    │   │   └── ...
    │   ├── task_preview/
    │   │   └── ...
    │   ├── bidding/
    │   │   └── ...
    │   ├── favorites/
    │   │   └── ...
    │   └── completed_tasks/
    │       └── ...
    │
    ├── provider/
    │   ├── dashboard/
    │   │   └── ...
    │   ├── bids/
    │   │   └── ...
    │   ├── provider_profile/
    │   │   └── ...
    │   └── earnings/
    │       └── ...
    │
    ├── admin/
    │   ├── dashboard/
    │   │   └── ...
    │   ├── user_management/
    │   │   └── ...
    │   └── task_management/
    │       └── ...
    │
    ├── chat/
    │   ├── model/
    │   ├── viewmodel/
    │   └── view/ → mobile/ + web/
    │
    ├── payment/
    │   └── ...
    │
    └── notification/
        └── ...
```

---

## MVVM Rule — Every Feature

```
feature/
 ├── model/        → Data classes, JSON parsing
 ├── viewmodel/    → State + API calls (ChangeNotifier)
 └── view/
     ├── mobile/   → Mobile UI only
     └── web/      → Web UI only
```

**ViewModels are shared. Views are always separate per platform.**

---

## Feature → Module Breakdown

| Module | Sub-features |
|---|---|
| `auth` | login, register, forgot password |
| `landing` | hero, categories, CTA |
| `seeker` | post_task, browse_providers, posted_tasks, task_preview, bidding, favorites, completed_tasks |
| `provider` | dashboard, bids, provider_profile, earnings |
| `admin` | dashboard, user_management, task_management |
| `chat` | room list, chat room |
| `payment` | payment flow, history |
| `notification` | list, mark read |

---

## Git Branching

```
main          ← stable / production
  └── develop ← active development
        ├── feature/auth
        ├── feature/landing
        ├── feature/seeker-post-task
        ├── feature/seeker-browse
        ├── feature/provider-dashboard
        ├── feature/admin
        ├── feature/chat
        └── feature/payment
```

Each developer branches from `develop`, then opens a PR back to `develop`.

---

## Implementation Phases

| Phase | Modules |
|---|---|
| **1 — Core** | `core/`, `routing/`, `app/`, `shared/` setup |
| **2 — Auth** | `auth/` login + register (mobile + web) |
| **3 — Seeker** | `landing/`, `post_task/`, `browse_providers/` |
| **4 — Provider** | `provider/dashboard/`, `provider/bids/` |
| **5 — Shared** | `chat/`, `payment/`, `notification/` |
| **6 — Admin** | `admin/` (web-first) |
| **7 — Polish** | Tests, responsive refinement, optimization |

---

## Packages

```yaml
dependencies:
  flutter_riverpod: ^3.x        # State management (Riverpod)
  riverpod_annotation: ^4.x     # Annotations for code generation
  go_router: ^13.x              # Routing (web URL support + ShellRoute)
  dio: ^5.x                     # HTTP client
  shared_preferences: ^2.x      # Local storage
  flutter_secure_storage: ^10.x # Secure token storage
  cached_network_image: ^3.x    # Image caching
  intl: ^0.20.x                 # Date/number formatting

dev_dependencies:
  riverpod_generator: ^4.x      # Code gen for providers
  build_runner: ^2.x            # Runs code generation
```
