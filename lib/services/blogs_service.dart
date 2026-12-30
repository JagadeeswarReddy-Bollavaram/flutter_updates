import 'package:http/http.dart' as http;

import '../models/content_item.dart';
import '../utils/rss_parser.dart';

class BlogsService {
  final http.Client _client;

  BlogsService({http.Client? client}) : _client = client ?? http.Client();

  static const Map<String, String> feeds = {
    'Flutter': 'https://medium.com/feed/flutter',
    'Dart': 'https://medium.com/feed/dartlang',
    'Android': 'https://android-developers.googleblog.com/feeds/posts/default',
    'FlutterAwesome': 'https://flutterawesome.com/rss/',
  };

  /// All feeds merged, newest first. Individual feed failures are tolerated;
  /// all failing throws.
  Future<List<ContentItem>> fetchBlogs() async {
    final results = await Future.wait(feeds.entries.map((entry) async {
      try {
        final response = await _client.get(
          Uri.parse(entry.value),
          headers: {
            'User-Agent': 'devpulse/1.0',
            'Accept': 'application/rss+xml, application/atom+xml, '
                'application/xml, text/xml',
          },
        );
        if (response.statusCode != 200) return <ContentItem>[];
        return RssParser.parse(
          response.body,
          platform: ContentPlatform.blog,
          sourceName: entry.key,
        );
      } catch (_) {
        return <ContentItem>[];
      }
    }));

    final posts = results.expand((r) => r).toList();
    if (posts.isEmpty) {
      throw Exception('All blog feeds failed');
    }
    posts.sort((a, b) => (b.publishedDate ?? DateTime(1970))
        .compareTo(a.publishedDate ?? DateTime(1970)));
    return posts;
  }
}
