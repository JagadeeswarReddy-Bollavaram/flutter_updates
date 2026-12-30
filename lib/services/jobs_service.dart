import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/content_item.dart';
import '../utils/env.dart';
import '../utils/rss_parser.dart';

class JobsService {
  final http.Client _client;

  JobsService({http.Client? client}) : _client = client ?? http.Client();

  /// Adzuna + Jooble merged, newest first. One source failing is tolerated;
  /// both failing throws.
  Future<List<ContentItem>> fetchJobs() async {
    final results = await Future.wait([
      _adzuna().then<List<ContentItem>>((v) => v).catchError((_) => <ContentItem>[]),
      _jooble().then<List<ContentItem>>((v) => v).catchError((_) => <ContentItem>[]),
    ]);
    final jobs = results.expand((r) => r).toList();
    if (jobs.isEmpty) {
      throw Exception('All job sources failed');
    }
    jobs.sort((a, b) => (b.publishedDate ?? DateTime(1970))
        .compareTo(a.publishedDate ?? DateTime(1970)));
    return jobs;
  }

  Future<List<ContentItem>> fetchFreelanceJobs() async {
    final uri =
        Uri.parse('https://www.freelancer.com/rss.xml?keyword=flutter');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Freelancer RSS failed: ${response.statusCode}');
    }
    return RssParser.parse(
      response.body,
      platform: ContentPlatform.jobBoard,
      type: ContentType.job,
      sourceName: 'Freelancer',
    );
  }

  Future<List<ContentItem>> _adzuna() async {
    if (Env.adzunaAppId.isEmpty || Env.adzunaAppKey.isEmpty) {
      throw Exception('Adzuna keys not configured');
    }
    final uri = Uri.parse(
        'https://api.adzuna.com/v1/api/jobs/us/search/1?app_id=${Env.adzunaAppId}&app_key=${Env.adzunaAppKey}&what=flutter%20developer&content-type=application/json');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Adzuna failed: ${response.statusCode}');
    }
    return parseAdzuna(response.body);
  }

  Future<List<ContentItem>> _jooble() async {
    if (Env.joobleApiKey.isEmpty) {
      throw Exception('Jooble key not configured');
    }
    final uri = Uri.parse('https://jooble.org/api/${Env.joobleApiKey}');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'keywords': 'flutter developer', 'location': 'Remote'}),
    );
    if (response.statusCode != 200) {
      throw Exception('Jooble failed: ${response.statusCode}');
    }
    return parseJooble(response.body);
  }

  static List<ContentItem> parseAdzuna(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final results = (json['results'] as List?) ?? [];
    return results.map((r) {
      final map = r as Map<String, dynamic>;
      final salaryMin = (map['salary_min'] as num?)?.round();
      final salaryMax = (map['salary_max'] as num?)?.round();
      return ContentItem(
        id: map['id']?.toString() ?? '',
        title: map['title'] ?? '',
        description: map['description'],
        author: (map['company'] as Map<String, dynamic>?)?['display_name'],
        publishedDate: DateTime.tryParse(map['created'] ?? ''),
        url: map['redirect_url'],
        platform: ContentPlatform.jobBoard,
        type: ContentType.job,
        platformSpecificData: {
          'source': 'Adzuna',
          'location':
              (map['location'] as Map<String, dynamic>?)?['display_name'] ??
                  '',
          if (salaryMin != null && salaryMax != null)
            'salary': '\$$salaryMin – \$$salaryMax',
        },
      );
    }).toList();
  }

  static List<ContentItem> parseJooble(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final jobs = (json['jobs'] as List?) ?? [];
    return jobs.map((j) {
      final map = j as Map<String, dynamic>;
      final link = map['link'] as String? ?? '';
      final salary = map['salary'] as String? ?? '';
      return ContentItem(
        id: map['id']?.toString() ?? link.hashCode.toString(),
        title: map['title'] ?? '',
        description: map['snippet'],
        author: map['company'],
        publishedDate: DateTime.tryParse(map['updated'] ?? ''),
        url: link,
        platform: ContentPlatform.jobBoard,
        type: ContentType.job,
        platformSpecificData: {
          'source': 'Jooble',
          'location': map['location'] ?? '',
          if (salary.isNotEmpty) 'salary': salary,
        },
      );
    }).toList();
  }
}
