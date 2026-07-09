# Flutter Updates — Task List

See tasks/plan.md for full acceptance criteria per task.

## Phase 1: Foundation
- [ ] T1: Env config (`env.dart` + gitignored `env.json`) + register all named routes (S)
- [ ] T2: Splash + session-aware startup; migrate login bloc → GetX; extract HomePage from main.dart (M)
- [ ] T3: Theme system — light/dark ThemeData, ThemeController, persisted (S)
- [ ] T4: Navigation drawer shell — user header, nav tiles, theme switch (S)
- [ ] CHECKPOINT 1: analyze clean, splash→auth→home works, human review

## Phase 2: Account flows
- [ ] T5: Logout — confirm dialog, deleteSession, offAllNamed login (XS)
- [ ] T6: Edit Profile — update name/email/password via Appwrite (M)
- [ ] CHECKPOINT 2: full auth lifecycle signup→login→edit→logout, human review

## Phase 3: Sidebar content flows (parallelizable after T4)
- [ ] T7: News — GNews service + page + parsing test (M)
- [ ] T8: Jobs — Adzuna+Jooble merged / Freelancer tabs + tests (M)
- [ ] T9: Discussions — HN Algolia + filter chip + test (S)
- [ ] T10: Blogs — shared rss_parser util + 4 keyless feeds + medium_service refactor (M)
- [ ] CHECKPOINT 3: all flows live data, tests pass, dark-mode pass, human review

## Phase 4: Release hardening
- [ ] T11: FeedStateView — loading/empty/error/offline everywhere; drop mock fallbacks (M)
- [ ] T12: Play Store identity — applicationId, icon, signing, minify, signed appbundle (M)
- [ ] T13: Test baseline — services, validators, theme, login widget test (M)
- [ ] CHECKPOINT 4: analyze+test clean, release smoke on device, keys rotated, privacy policy

## Open questions (answer before T12)
- [ ] Final app name + applicationId ("Flutter" trademark risk in name)
- [ ] Gemini AI chat: keep? (key must move to env either way)
- [ ] iOS in scope?
