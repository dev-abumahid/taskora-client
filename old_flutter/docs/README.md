# Developer Onboarding — Service Marketplace AU

## Quick Start

```bash
git clone <repo-url>
cd service_marketplace_au_frontend
flutter pub get
flutter run                    # runs on connected device (mobile)
flutter run -d chrome          # runs on web
```

---

## Docs Index

| File | What it covers |
|---|---|
| [01_project_structure.md](./01_project_structure.md) | Full folder layout, module breakdown, phases, packages |
| [02_web_mobile_guidelines.md](./02_web_mobile_guidelines.md) | Routing, state management, platform rules, scaling guide |
| [03_branching_strategy.md](./03_branching_strategy.md) | Branch naming, commit format, PR checklist, release flow |

---

## Key Rules (read before coding)

1. **`kIsWeb` only in `main.dart`** — never in ViewModels or feature Views
2. **Route paths only in `route_names.dart`** — never hardcode strings
3. **ViewModels have zero Flutter imports** — pure `foundation.dart` only
4. **Mobile views → `view/mobile/`**, Web views → `view/web/`
5. **Branch from `develop`** — never commit directly to `main`

---

## Branch Workflow

```bash
git checkout develop
git pull origin develop
git checkout -b feature/your-feature-name

# ... do your work ...

git push origin feature/your-feature-name
# open PR → develop
```
