import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/content_item.dart';
import '../utils/env.dart';

class NewsService {
  final http.Client _client;

  NewsService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<ContentItem>> fetchFlutterNews({int maxResults = 20}) async {
    if (Env.gnewsApiKey.isEmpty) {
      throw Exception('GNews API key not configured');
    }
    final uri = Uri.parse(
        'https://gnews.io/api/v4/search?q=flutter&lang=en&max=$maxResults&apikey=${Env.gnewsApiKey}');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('GNews failed: ${response.statusCode}');
    }
    return parseGnews(response.body);
  }

  static List<ContentItem> parseGnews(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final articles = (json['articles'] as List?) ?? [];
    return articles.map((a) {
      final map = a as Map<String, dynamic>;
      final url = map['url'] as String? ?? '';
      return ContentItem(
        id: url.hashCode.toString(),
        title: map['title'] ?? '',
        description: map['description'],
        author: (map['source'] as Map<String, dynamic>?)?['name'],
        publishedDate: DateTime.tryParse(map['publishedAt'] ?? ''),
        url: url,
        platform: ContentPlatform.news,
        type: ContentType.post,
        thumbnailUrl: map['image'],
        platformSpecificData: {
          'source': (map['source'] as Map<String, dynamic>?)?['name'] ?? '',
        },
      );
    }).toList();
  }
}
