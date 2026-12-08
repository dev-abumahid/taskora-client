# Git Branching Strategy — Service Marketplace AU

## Branch Structure

```
main
 └── develop
       ├── feature/auth
       ├── feature/landing
       ├── feature/seeker-post-task
       ├── feature/seeker-browse-providers
       ├── feature/seeker-posted-tasks
       ├── feature/seeker-bidding
       ├── feature/provider-dashboard
       ├── feature/provider-bids
       ├── feature/provider-profile
       ├── feature/admin
       ├── feature/chat
       ├── feature/payment
       └── feature/notification
```

| Branch | Purpose |
|---|---|
| `main` | Production — stable, deployable only |
| `develop` | Active development — all features merge here |
| `feature/*` | One branch per feature module |

---

## Rules

1. **Never commit directly to `main` or `develop`**
2. **Always branch from `develop`** — not from another feature branch
3. **One feature = one branch** — don't mix unrelated work
4. **Open PR to `develop`** — not to `main`
5. **Delete the branch after merge**

---

## Starting a New Feature

```bash
# 1. Always start from latest develop
git checkout develop
git pull origin develop

# 2. Create your feature branch
git checkout -b feature/your-feature-name

# 3. Work on it, commit often
git add .
git commit -m "feat(auth): add login screen mobile"

# 4. Push to remote
git push origin feature/your-feature-name

# 5. Open PR → develop on GitHub
```

---

## Feature Branch Names

Follow this naming convention — use lowercase with hyphens:

| Module | Branch name |
|---|---|
| Auth (login, register) | `feature/auth` |
| Landing page | `feature/landing` |
| Seeker — Post a Task | `feature/seeker-post-task` |
| Seeker — Browse Providers | `feature/seeker-browse-providers` |
| Seeker — My Tasks | `feature/seeker-posted-tasks` |
| Seeker — Task Preview | `feature/seeker-task-preview` |
| Seeker — Bidding | `feature/seeker-bidding` |
| Seeker — Favorites | `feature/seeker-favorites` |
| Seeker — Completed Tasks | `feature/seeker-completed-tasks` |
| Provider — Dashboard | `feature/provider-dashboard` |
| Provider — Bids | `feature/provider-bids` |
| Provider — Profile | `feature/provider-profile` |
| Provider — Earnings | `feature/provider-earnings` |
| Admin (all sub-modules) | `feature/admin` |
| Chat | `feature/chat` |
| Payment | `feature/payment` |
| Notification | `feature/notification` |
| Bug fix | `fix/short-description` |
| Hotfix on production | `hotfix/short-description` |

---

## Commit Message Format

```
type(scope): short description

feat     → new feature
fix      → bug fix
chore    → config, deps, tooling
refactor → code restructure (no behavior change)
style    → formatting only
docs     → documentation
```

**Examples:**
```bash
git commit -m "feat(auth): implement login screen mobile"
git commit -m "feat(seeker): add post task viewmodel"
git commit -m "fix(routing): correct redirect after login"
git commit -m "chore: update pubspec dependencies"
git commit -m "docs: update branching strategy"
```

---

## PR Rules Before Merging to `develop`

- [ ] `flutter analyze` passes with no errors
- [ ] Feature works on both mobile and web (where applicable)
- [ ] No hardcoded strings — use `AppConstants`, `RouteNames`, `AppDimens`
- [ ] ViewModel has no Flutter/UI imports
- [ ] At least one reviewer approves the PR

---

## Release to `main`

Only the tech lead merges `develop → main`:

```bash
git checkout main
git merge develop --no-ff -m "release: v1.x.0"
git tag v1.x.0
git push origin main --tags
```
