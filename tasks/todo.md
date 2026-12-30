# DevPulse — Task List

See tasks/plan.md for full acceptance criteria per task.

## Phase 1: Foundation
- [x] T1: Env config (`env.dart` + gitignored `env.json`) + register all named routes (S)
- [x] T2: Splash + session-aware startup; migrate login bloc → GetX; extract HomePage from main.dart (M)
- [x] T3: Theme system — light/dark ThemeData, ThemeController, persisted (S)
- [x] T4: Navigation drawer shell — user header, nav tiles, theme switch (S)
- [x] CHECKPOINT 1: analyze clean (0 errors) — pending: manual splash→auth→home run on device

## Phase 2: Account flows
- [x] T5: Logout — confirm dialog, deleteSession, offAllNamed login (XS)
- [x] T6: Edit Profile — update name/email/password via Appwrite (M)
- [x] CHECKPOINT 2 — pending: manual auth lifecycle run on device

## Phase 3: Sidebar content flows
- [x] T7: News — GNews service + page + parsing test (M)
- [x] T8: Jobs — Adzuna+Jooble merged / Freelancer tabs + tests (M)
- [x] T9: Discussions — HN Algolia + filter chip + test (S)
- [x] T10: Blogs — shared rss_parser util + 4 keyless feeds + medium_service refactor (M)
- [x] CHECKPOINT 3: parsing tests pass — pending: live-data + dark-mode manual pass

## Phase 4: Release hardening
- [x] T11: FeedStateView on all new pages; mock fallbacks dropped (Medium, YouTube)
- [x] T12: applicationId com.jagadeeswar.devpulse, label DevPulse, key.properties signing (debug fallback), minify+shrink on, release APK builds — pending: launcher icon, real upload keystore
- [x] T13: Test baseline — rss parser, service parsing, validators, theme, login widget test (13 tests green)
- [ ] CHECKPOINT 4 (user actions): rotate leaked API keys, create upload keystore + key.properties, launcher icon assets, privacy policy URL, device smoke test

## Resolved decisions
- App name: DevPulse (`com.jagadeeswar.devpulse`)
- Home tabs (stability order): pub.dev, Reddit, YouTube, Medium
- Gemini AI chat: kept, key via env
- iOS: out of scope

## Remaining debt
- pubdev_service scrapes pub.dev HTML (fragile; migrate to JSON API + per-package fetch later)
- Old home-tab pages keep their own state handling (not retrofitted onto FeedStateView)
- firebase_core/messaging deps present but unconfigured on Android (no google-services.json)
