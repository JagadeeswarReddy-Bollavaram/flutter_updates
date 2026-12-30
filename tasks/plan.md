# Implementation Plan: Flutter Updates App

## Overview

Evolve the existing `flutter_updates` app (Appwrite auth + 4-tab feed) into a Play-Store-ready "Flutter Updates" aggregator. Homepage keeps exactly 4 content types (Reddit, pub.dev, YouTube, Medium — already built). A navigation drawer adds: News, Jobs, Discussions (HN), Blogs, plus Theme toggle, Edit Profile, and Logout. Finish with release hardening (secrets, app identity, states, tests).

## Architecture Decisions

- **Keep existing structure** — `pages/` + `services/` + `ContentItem` unified model. New sources extend `ContentPlatform`/`ContentType` enums; every service returns `List<ContentItem>`.
- **Standardize on GetX** for new code (controller + binding + named routes via `AppPages`). Login bloc migrated to GetX only when touched (Task 2 touches it for session routing — migrate then, it's 38 lines).
- **Do NOT rename dart package** (`test_app`). Play Store cares about `applicationId` + label only. Renaming the package churns every import for zero user value.
- **Theme:** GetX `ThemeController` + `Get.changeThemeMode`, persisted in `shared_preferences` (already a dependency). Light/dark/system.
- **Secrets:** all API keys via `--dart-define-from-file=env.json` (gitignored), read in `lib/utils/env.dart`. Keys in the postman export are burned — rotate before release.
- **News source:** GNews primary (NewsAPI free tier blocks production apps — dev fallback only).
- **Jobs:** one Jobs page with 2 tabs — "Jobs" (Adzuna + Jooble merged) and "Freelance" (Freelancer RSS). One page, one drawer entry.
- **Blogs:** one Blogs page aggregating Flutter blog, Dart blog, Android Developers blog, FlutterAwesome (all RSS/Atom, no keys).
- **No new dependencies** except `flutter_secure_storage`-class packages are NOT needed; existing `http`, `xml`, `shared_preferences`, `get` cover everything. Launcher icon via `flutter_launcher_icons` (dev dep only).

## Screen Map

```
Splash (session check)
 ├─ no session → Login ↔ Signup
 └─ session → Home (Scaffold + Drawer)
      ├─ bottom nav: Reddit | pub.dev | YouTube | Medium   (max 4 — locked)
      ├─ FAB → AI Chat (existing)
      └─ Drawer:
           header: user name/email (Appwrite account)
           → News        (GNews)
           → Jobs        (Adzuna + Jooble | Freelancer tabs)
           → Discussions (HN Algolia)
           → Blogs       (Flutter/Dart/Android/FlutterAwesome feeds)
           ─────────
           → Edit Profile
           ⇄ Theme toggle (light/dark/system)
           → Logout (confirm dialog)
```

## Dependency Graph

```
T1 env.dart + route registry        (foundation)
    ├── T2 splash/session routing + login→GetX
    ├── T3 ThemeController + dark theme
    └── T4 Drawer shell (needs T3 for toggle slot)
            ├── T5 Logout
            ├── T6 Edit Profile
            ├── T7 News page
            ├── T8 Jobs page
            ├── T9 Discussions page
            └── T10 Blogs page
T11 error/empty/retry polish        (needs T7–T10)
T12 Play Store identity + release   (independent, last)
T13 tests                           (parallel with T11/T12)
```

---

## Task List

### Phase 1: Foundation

## Task 1: Env config + route registry

**Description:** Create `lib/utils/env.dart` reading YouTube/GNews/Adzuna/Jooble/NewsAPI keys via `String.fromEnvironment`; add gitignored `env.json` + `env.json.example`. Register ALL routes (login, signup, home, news, jobs, discussions, blogs, profile) in `AppRoutes`/`AppPages` so later tasks just add pages.

**Acceptance criteria:**
- [ ] No API key literal anywhere under `lib/`
- [ ] `flutter run --dart-define-from-file=env.json` boots; YouTube tab still loads
- [ ] `env.json` in `.gitignore`, `env.json.example` committed with empty values

**Verification:** `grep -rE "AIza|apikey|app_key" lib/` → no hits; `flutter analyze` clean; run app, YouTube tab loads.

**Dependencies:** None
**Files:** `lib/utils/env.dart` (new), `lib/services/youtube_service.dart`, `lib/app_routes/*`, `.gitignore`, `env.json.example`
**Scope:** S

## Task 2: Splash + session-aware startup, login → GetX

**Description:** App must not skip auth. Extract `HomePage` out of `main.dart` into `lib/pages/home_page.dart`. Add splash screen that calls `GlobalVariables.acc.get()` — session → Home, else → Login. Migrate login bloc (38 lines) to a GetX `LoginController`; delete bloc files; all auth navigation via `Get.offAllNamed`.

**Acceptance criteria:**
- [ ] Cold start with no session lands on Login; after login lands on Home
- [ ] Kill + relaunch with session lands on Home directly
- [ ] `flutter_bloc` removed from pubspec; no bloc imports remain

**Verification:** manual run both paths; `flutter analyze` clean; `grep -r flutter_bloc lib/` empty.

**Dependencies:** Task 1
**Files:** `lib/main.dart`, `lib/pages/home_page.dart` (new), `lib/pages/splash_page.dart` (new), `lib/login/*`, `pubspec.yaml`
**Scope:** M

## Task 3: Theme system

**Description:** `ThemeController` (GetX, permanent) holding `ThemeMode`, persisted to `shared_preferences`. Define light + dark `ThemeData` (Material 3, seed color) in `lib/utils/app_theme.dart`. Wire into `GetMaterialApp` (`theme`/`darkTheme`/`themeMode`).

**Acceptance criteria:**
- [ ] Toggling mode restyles app instantly, no restart
- [ ] Chosen mode survives app restart
- [ ] All existing pages readable in dark mode (no hardcoded `Colors.white` scaffolds left in login/signup)

**Verification:** manual toggle + relaunch; visual pass over all pages in dark mode.

**Dependencies:** Task 2
**Files:** `lib/utils/app_theme.dart` (new), `lib/controllers/theme_controller.dart` (new), `lib/main.dart`, login/signup pages (remove hardcoded colors)
**Scope:** S

## Task 4: Navigation drawer shell

**Description:** `AppDrawer` widget on Home scaffold: header showing Appwrite user name/email (fetched once via controller), nav tiles for News/Jobs/Discussions/Blogs (routes from T1 — pages can be placeholders), divider, Edit Profile tile, theme mode switch, Logout tile (action wired in T5). Bottom nav stays exactly 4 items.

**Acceptance criteria:**
- [ ] Drawer opens from Home, header shows real logged-in user name + email
- [ ] Each tile navigates to its named route (placeholder scaffold OK)
- [ ] Theme switch in drawer works (uses T3 controller)

**Verification:** manual — open drawer, tap every tile, toggle theme.

**Dependencies:** Task 3
**Files:** `lib/commonWidgets/app_drawer.dart` (new), `lib/pages/home_page.dart`
**Scope:** S

### Checkpoint 1: Foundation
- [ ] `flutter analyze` clean, app boots through splash→auth→home
- [ ] Theme + drawer functional; existing 4 tabs unaffected
- [ ] Human review before Phase 2

### Phase 2: Account flows

## Task 5: Logout

**Description:** Drawer logout tile → confirm dialog → `acc.deleteSession(sessionId: 'current')` → clear any cached prefs (not theme) → `Get.offAllNamed(login)`. Loading state + error snackbar.

**Acceptance criteria:**
- [ ] Logout returns to Login; back button does not re-enter Home
- [ ] Relaunch after logout lands on Login

**Verification:** manual logout + back-press + relaunch.

**Dependencies:** Task 4
**Files:** `lib/commonWidgets/app_drawer.dart`, small `lib/controllers/session_controller.dart` (new)
**Scope:** XS

## Task 6: Edit Profile

**Description:** Profile page (GetX controller+binding): shows current name/email; edit name (`acc.updateName`), email (`acc.updateEmail`, needs password), password (`acc.updatePassword`, needs old password). Reuse `AppTextField`/`AppFilledButton` + existing validators. Success/error snackbars; drawer header refreshes after update.

**Acceptance criteria:**
- [ ] Name change persists (visible in drawer header after save and after relaunch)
- [ ] Email/password update paths handle wrong-password error with readable message
- [ ] Form validation blocks empty/invalid input

**Verification:** manual — update each field, relaunch, re-login with new password.

**Dependencies:** Task 4
**Files:** `lib/pages/profile/` (view + controller + binding, new), `lib/app_routes/app_pages.dart`
**Scope:** M

### Checkpoint 2: Account
- [ ] Full auth lifecycle works: signup → login → edit profile → logout → login
- [ ] Human review before Phase 3

### Phase 3: Sidebar content flows (vertical slices — each = service + page + drawer wiring)

## Task 7: News flow

**Description:** `NewsService` fetching GNews (`Env.gnewsKey`), mapping to `ContentItem` (add `news` platform enum value). NewsAPI as dev-only fallback. News page: list with thumbnail/title/source/date, tap → `url_launcher`, pull-to-refresh. Follow `medium_service.dart` error-fallback pattern.

**Acceptance criteria:**
- [ ] News page lists ≥10 live articles, opens in browser on tap
- [ ] Airplane mode → friendly error + retry button (no crash)

**Verification:** unit test for GNews JSON→ContentItem mapping (fixture); manual online/offline run.

**Dependencies:** Task 4 | **Files:** `lib/services/news_service.dart`, `lib/pages/news/` (new), enum edit in `content_item.dart`, `test/news_service_test.dart` | **Scope:** M

## Task 8: Jobs flow

**Description:** `JobsService`: Adzuna (GET) + Jooble (POST JSON) merged into one list, Freelancer RSS separate. Jobs page with 2 tabs: "Jobs" and "Freelance". `ContentType.job` already exists. Cards: title, company, location, salary-if-present, posted date; tap → browser.

**Acceptance criteria:**
- [ ] Both tabs list live results; one upstream failing does not blank the merged tab
- [ ] Tap opens listing URL

**Verification:** unit tests for Adzuna JSON + Jooble JSON + Freelancer XML parsing (fixtures); manual run.

**Dependencies:** Task 4 | **Files:** `lib/services/jobs_service.dart`, `lib/pages/jobs/` (new), `test/jobs_service_test.dart` | **Scope:** M

## Task 9: Discussions flow (Hacker News)

**Description:** `HnService` for `hn.algolia.com/api/v1/search?tags=story&query=flutter` (plus who-is-hiring variant as a filter chip). Page: title, points, comment count, age; tap → HN item URL.

**Acceptance criteria:**
- [ ] Live results with points/comments shown
- [ ] Filter chip switches between stories and hiring threads

**Verification:** unit test for Algolia JSON parsing; manual run.

**Dependencies:** Task 4 | **Files:** `lib/services/hn_service.dart`, `lib/pages/discussions/` (new), `test/hn_service_test.dart` | **Scope:** S

## Task 10: Blogs flow

**Description:** `BlogsService` aggregating 4 keyless feeds: Flutter blog (medium/feed/flutter), Dart blog (medium/feed/dartlang), Android Developers (Atom), FlutterAwesome (RSS). Reuse/extract the RSS parsing already in `medium_service.dart` into a shared `rss_parser.dart` util instead of duplicating. Source filter chips on page.

**Acceptance criteria:**
- [ ] All 4 sources render in one chronological list; chips filter by source
- [ ] `medium_service.dart` uses the same extracted parser (no duplicate RSS code)

**Verification:** unit test parser against RSS + Atom fixtures; manual run; existing Medium tab still works.

**Dependencies:** Task 4 | **Files:** `lib/utils/rss_parser.dart` (new), `lib/services/blogs_service.dart`, `lib/pages/blogs/` (new), `lib/services/medium_service.dart` (refactor), `test/rss_parser_test.dart` | **Scope:** M

### Checkpoint 3: Content flows
- [ ] All drawer flows show live data; all service tests pass
- [ ] Dark mode visual pass on new pages
- [ ] Human review before Phase 4

### Phase 4: Release hardening

## Task 11: State polish — loading/empty/error/offline

**Description:** One shared `FeedStateView` widget (loading shimmer-or-spinner, empty message, error + retry) used by all 4 new pages + retrofit onto the 4 home tabs where trivial. Consistent pull-to-refresh everywhere. Remove remaining mock-data fallbacks in favor of honest error states (mock data in prod is a Play-Store-quality smell).

**Acceptance criteria:**
- [ ] Airplane mode on every page → error + retry, never spinner-forever or fake data
- [ ] Retry after network restore recovers without app restart

**Verification:** manual offline sweep of all pages.

**Dependencies:** Tasks 7–10 | **Files:** `lib/commonWidgets/feed_state_view.dart` (new), feed pages, services (drop mocks) | **Scope:** M

## Task 12: Play Store identity + release build

**Description:** Set `applicationId` (e.g. `com.jagadeeswar.flutterupdates`), app label "Flutter Updates", launcher icon (`flutter_launcher_icons` dev dep), version `1.0.0+1` confirmed, release signing config via `key.properties` (gitignored) + upload keystore, minify/shrink enabled with proguard rules kept, `INTERNET` permission verified. Produce a signed `appbundle`.

**Acceptance criteria:**
- [ ] `flutter build appbundle --dart-define-from-file=env.json` succeeds, signed with release key
- [ ] Installed release build: correct name, icon, all flows work (minification didn't break http/xml)

**Verification:** `bundletool` or install `--release` APK on device; full manual smoke.

**Dependencies:** none hard (do last) | **Files:** `android/app/build.gradle`, `AndroidManifest.xml`, `key.properties` (gitignored), icon assets, `pubspec.yaml` | **Scope:** M

## Task 13: Test suite baseline

**Description:** Replace dead `widget_test.dart`. Keep what Phase 3 added (service parsing tests) and add: validators unit tests, ThemeController persistence test, one widget test for Login form validation, one for drawer navigation.

**Acceptance criteria:**
- [ ] `flutter test` green in CI-able single command
- [ ] Parsing tests cover every service (reddit/pubdev/youtube included)

**Verification:** `flutter test` passes from clean checkout.

**Dependencies:** Tasks 2,3,7–10 | **Files:** `test/**` | **Scope:** M

### Checkpoint 4: Ship
- [ ] `flutter analyze` + `flutter test` clean
- [ ] Signed release bundle smoke-tested on device
- [ ] Keys rotated (postman-leaked keys revoked)
- [ ] Privacy policy URL ready (Play Console requires it — account data collected via Appwrite)

## Risks and Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| API keys in postman export already public | High | Rotate all keys (YouTube, GNews, NewsAPI, Adzuna, Jooble) before release; env.json pattern from T1 |
| NewsAPI free tier blocks production | Med | GNews is primary; NewsAPI dev-only fallback |
| GNews/Adzuna free-tier rate limits | Med | Simple in-memory cache per session; honest error state on 429 |
| Reddit blocks default user-agents | Med | Set custom User-Agent header (existing reddit page may already handle) |
| Medium RSS is flaky/truncated | Low | Already handled by multi-feed fallback pattern |
| R8 minification breaks reflection-free code | Low | Release build smoke test in T12, not launch day |

## Open Questions

1. **App name/id:** "Flutter Updates" + `com.jagadeeswar.flutterupdates` OK? (Google may reject app names starting with "Flutter" trademark — consider "FlutterPulse"/"Dev Updates".)
2. **AI chat (Gemini) stays?** Its key must also move to env config; not in postman scope but present in code.
3. iOS out of scope for now (Play Store only)?
