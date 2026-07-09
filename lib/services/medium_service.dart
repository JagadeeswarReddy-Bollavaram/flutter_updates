import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/content_item.dart';
import '../utils/rss_parser.dart';

class MediumService {
  final http.Client _client;

  MediumService({http.Client? client}) : _client = client ?? http.Client();

  // Medium RSS feeds for Flutter-related publications
  static const List<String> flutterRssFeeds = [
    'https://medium.com/feed/tag/flutter',
    'https://medium.com/feed/flutter-community',
    'https://medium.com/feed/flutter',
  ];

  Future<List<ContentItem>> searchFlutterArticles({
    String query = 'flutter',
    int maxResults = 20,
  }) async {
    final articles = <ContentItem>[];

    for (final feedUrl in flutterRssFeeds) {
      try {
        final response = await _client.get(
          Uri.parse(feedUrl),
          headers: {
            'User-Agent': 'devpulse/1.0',
            'Accept': 'application/rss+xml, application/xml, text/xml',
          },
        );
        if (response.statusCode != 200) continue;
        articles.addAll(RssParser.parse(
          response.body,
          platform: ContentPlatform.medium,
          maxResults: maxResults,
          metricsOf: (description) => {
            'readingTime': _estimateReadingTime(description),
          },
        ));
        if (articles.length >= maxResults) break;
      } catch (e) {
        debugPrint('Error fetching from $feedUrl: $e');
        continue;
      }
    }

    if (articles.isEmpty) {
      throw Exception('All Medium feeds failed');
    }

    if (query.isNotEmpty && query.toLowerCase() != 'flutter') {
      articles.removeWhere((article) =>
          !article.title.toLowerCase().contains(query.toLowerCase()) &&
          !(article.description?.toLowerCase().contains(query.toLowerCase()) ??
              false));
    }

    articles.sort((a, b) => (b.publishedDate ?? DateTime(1970))
        .compareTo(a.publishedDate ?? DateTime(1970)));

    return articles.take(maxResults).toList();
  }

  static int _estimateReadingTime(String? content) {
    if (content == null || content.isEmpty) return 3;
    final wordCount = content.split(' ').length;
    return (wordCount / 200).ceil(); // Average reading speed: 200 words/minute
  }
}
