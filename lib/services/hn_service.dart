import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/content_item.dart';

class HnService {
  final http.Client _client;

  HnService({http.Client? client}) : _client = client ?? http.Client();

  /// [hiring] switches to "who is hiring" threads.
  Future<List<ContentItem>> fetchDiscussions({bool hiring = false}) async {
    final tags = hiring ? 'story,author_whoishiring' : 'story';
    final uri = Uri.parse(
        'https://hn.algolia.com/api/v1/search?tags=$tags&query=flutter');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('HN search failed: ${response.statusCode}');
    }
    return parseHits(response.body);
  }

  static List<ContentItem> parseHits(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final hits = (json['hits'] as List?) ?? [];
    return hits.map((h) {
      final map = h as Map<String, dynamic>;
      final objectId = map['objectID'] as String? ?? '';
      final hnUrl = 'https://news.ycombinator.com/item?id=$objectId';
      return ContentItem(
        id: objectId,
        title: map['title'] ?? map['story_title'] ?? '',
        description: null,
        author: map['author'],
        publishedDate: DateTime.tryParse(map['created_at'] ?? ''),
        // Comments page is the useful destination for a discussion.
        url: hnUrl,
        platform: ContentPlatform.hackernews,
        type: ContentType.post,
        metrics: {
          'likes': map['points'] ?? 0,
          'comments': map['num_comments'] ?? 0,
        },
        platformSpecificData: {
          'source': 'Hacker News',
          'externalUrl': map['url'] ?? '',
        },
      );
    }).toList();
  }
}
