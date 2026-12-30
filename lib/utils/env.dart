/// Compile-time secrets. Pass with:
/// flutter run --dart-define-from-file=env.json
/// Empty value => the owning service falls back to a friendly error state.
class Env {
  static const String youtubeApiKey = String.fromEnvironment('YOUTUBE_API_KEY');
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String gnewsApiKey = String.fromEnvironment('GNEWS_API_KEY');
  static const String newsApiKey = String.fromEnvironment('NEWS_API_KEY');
  static const String adzunaAppId = String.fromEnvironment('ADZUNA_APP_ID');
  static const String adzunaAppKey = String.fromEnvironment('ADZUNA_APP_KEY');
  static const String joobleApiKey = String.fromEnvironment('JOOBLE_API_KEY');
}
