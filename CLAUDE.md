# CLAUDE.md — flutter_updates ("Flutter Updates" app)

Flutter app that aggregates Flutter-ecosystem updates (news, packages, videos, articles, jobs, discussions) from public APIs/RSS feeds. Auth + user profile backed by Appwrite Cloud.

## Current state (as of init)

- **Dart package name:** `test_app` (imports use `package:test_app/...`). Do NOT rename the package — for Play Store only `applicationId` and app label matter.
- **Flutter SDK:** ^3.6.2, Material 3.
- **Auth:** Appwrite Cloud (`nyc.cloud.appwrite.io`, project `68a0318c003afb94e167`). Client built in `lib/utils/getClient.dart`, `Account` stored in `GlobalVariables.acc` (`lib/utils/constants.dart`).
- **Entry:** `lib/main.dart` — currently launches `HomePage` directly (skips login). HomePage lives inside main.dart with a 4-tab `BottomNavigationBar` (Reddit, pub.dev, YouTube, Medium) + FAB → Gemini AI chat page.
- **State management:** MIXED — login uses `flutter_bloc`, signup + AI chat use GetX (controller/binding). Navigation is a mix of raw `Navigator` and `Get.to`. New code should use **GetX** (controller + binding + `Get.toNamed`), which is the dominant pattern.
- **Routing:** `lib/app_routes/` — `AppRoutes` (path constants), `AppPages` (GetPage list, only signup registered). Most navigation bypasses it.

## Layout

```
lib/
  main.dart                 # app bootstrap + HomePage (4-tab bottom nav)
  app_routes/               # AppRoutes (paths), AppPages (GetPage list)
  login/                    # bloc pattern (bloc/, view/)
  signup/                   # GetX pattern (controller/, views/, binding/)
  pages/                    # feature pages: reddit, pubdev, youtube, medium, ai_interaction
  services/                 # HTTP fetch + parse per source (medium, pubdev, youtube)
  models/                   # ContentItem (unified feed model), pubdev_package, chat_message
  commonWidgets/            # AppTextField, AppFilledButton, dropdown, button_loader
  utils/                    # constants (GlobalVariables), getClient (Appwrite), validators
```

## Key conventions

- `ContentItem` (`lib/models/content_item.dart`) is the unified model for all feed content — platform enum + type enum + metrics map. Extend its enums for new sources; don't invent parallel models.
- Services return `List<ContentItem>`, catch errors internally, fall back to mock data on failure (see `medium_service.dart`).
- RSS/XML parsed with `package:xml`; JSON with `dart:convert`; HTTP with `package:http`.
- Reusable inputs/buttons in `commonWidgets/` — use them, don't restyle inline.

## Data sources (from postman collection)

| Source | URL | Auth | Notes |
|---|---|---|---|
| Reddit r/flutterdev | reddit.com/r/flutterdev/top.json | none | JSON |
| pub.dev | pub.dev/api/search?q=flutter | none | use JSON API, not HTML page |
| Medium tags/pubs | medium.com/feed/{tag/flutter, flutter, dartlang, flutter-community} | none | RSS |
| Android blog | android-developers.googleblog.com/feeds/posts/default | none | Atom |
| FlutterAwesome | flutterawesome.com/rss/ | none | RSS |
| YouTube (Flutter channel) | googleapis.com/youtube/v3/playlistItems | API key | |
| GNews | gnews.io/api/v4/search?q=flutter | API key | primary news source |
| NewsAPI | newsapi.org/v2/everything | API key | free tier is dev-only (blocks prod) — fallback/dev only |
| Adzuna jobs | api.adzuna.com/v1/api/jobs/us/search/1 | app_id+key | |
| Jooble jobs | jooble.org/api/{key} | key in path | POST with JSON body |
| Freelancer | freelancer.com/rss.xml?keyword=flutter | none | RSS |
| HN (Algolia) | hn.algolia.com/api/v1/search?query=flutter | none | discussions/hiring |

**API keys:** never hardcode in committed source. Pass via `--dart-define` and read with `String.fromEnvironment` in `lib/utils/env.dart`.

## Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter run --dart-define-from-file=env.json    # env.json is gitignored
flutter build appbundle --dart-define-from-file=env.json
```

## Known debt

- Login flow is bloc; rest is GetX (standardize on GetX when touched).
- `main.dart` skips auth — must check Appwrite session at startup.
- API keys currently visible in the postman collection — rotate before release.
