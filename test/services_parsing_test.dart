import 'package:flutter_test/flutter_test.dart';
import 'package:test_app/models/content_item.dart';
import 'package:test_app/services/hn_service.dart';
import 'package:test_app/services/jobs_service.dart';
import 'package:test_app/services/news_service.dart';

void main() {
  test('GNews response maps to ContentItem', () {
    const body = '''
    {"totalArticles":1,"articles":[{
      "title":"Flutter grows",
      "description":"Framework news",
      "url":"https://news.example.com/a",
      "image":"https://news.example.com/a.png",
      "publishedAt":"2025-07-01T10:00:00Z",
      "source":{"name":"Example News"}
    }]}''';

    final items = NewsService.parseGnews(body);
    expect(items, hasLength(1));
    expect(items.first.title, 'Flutter grows');
    expect(items.first.platform, ContentPlatform.news);
    expect(items.first.platformSpecificData['source'], 'Example News');
    expect(items.first.publishedDate, DateTime.utc(2025, 7, 1, 10));
  });

  test('Adzuna response maps to ContentItem with salary and location', () {
    const body = '''
    {"results":[{
      "id":"123",
      "title":"Flutter Developer",
      "description":"Build apps",
      "company":{"display_name":"Acme"},
      "location":{"display_name":"Austin, TX"},
      "salary_min":90000,
      "salary_max":120000,
      "redirect_url":"https://adzuna.example.com/123",
      "created":"2025-06-20T00:00:00Z"
    }]}''';

    final items = JobsService.parseAdzuna(body);
    expect(items, hasLength(1));
    expect(items.first.author, 'Acme');
    expect(items.first.type, ContentType.job);
    expect(items.first.platformSpecificData['location'], 'Austin, TX');
    expect(items.first.platformSpecificData['salary'], contains('90000'));
  });

  test('Jooble response maps to ContentItem', () {
    const body = '''
    {"jobs":[{
      "id":9,
      "title":"Remote Flutter Dev",
      "snippet":"Work remote",
      "company":"Globex",
      "location":"Remote",
      "salary":"",
      "link":"https://jooble.example.com/9",
      "updated":"2025-06-25T00:00:00Z"
    }]}''';

    final items = JobsService.parseJooble(body);
    expect(items, hasLength(1));
    expect(items.first.title, 'Remote Flutter Dev');
    expect(items.first.author, 'Globex');
    // Empty salary must not create a salary entry.
    expect(items.first.platformSpecificData.containsKey('salary'), isFalse);
  });

  test('HN hits map to ContentItem with points and comments', () {
    const body = '''
    {"hits":[{
      "objectID":"42",
      "title":"Flutter discussion",
      "author":"pg",
      "points":150,
      "num_comments":89,
      "created_at":"2025-07-05T08:00:00Z",
      "url":"https://external.example.com"
    }]}''';

    final items = HnService.parseHits(body);
    expect(items, hasLength(1));
    expect(items.first.likes, 150);
    expect(items.first.comments, 89);
    expect(items.first.url, 'https://news.ycombinator.com/item?id=42');
    expect(items.first.platformSpecificData['externalUrl'],
        'https://external.example.com');
  });
}
