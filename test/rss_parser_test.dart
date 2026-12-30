import 'package:flutter_test/flutter_test.dart';
import 'package:test_app/models/content_item.dart';
import 'package:test_app/utils/rss_parser.dart';

const _rssFixture = '''
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:dc="http://purl.org/dc/elements/1.1/"
     xmlns:media="http://search.yahoo.com/mrss/">
  <channel>
    <title>Test Feed</title>
    <item>
      <title>Flutter 4 released</title>
      <description>&lt;p&gt;Big &amp;amp; bold release notes&lt;/p&gt;</description>
      <link>https://example.com/flutter-4</link>
      <dc:creator>Jane Dev</dc:creator>
      <pubDate>Tue, 08 Jul 2025 10:30:00 GMT</pubDate>
      <media:content url="https://example.com/thumb.png" />
    </item>
    <item>
      <title>Second post</title>
      <description>Plain text</description>
      <link>https://example.com/second</link>
      <pubDate>2025-07-01T09:00:00Z</pubDate>
    </item>
  </channel>
</rss>
''';

const _atomFixture = '''
<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
  <title>Android Developers Blog</title>
  <entry>
    <title>Jetpack update</title>
    <summary>Summary text</summary>
    <link rel="alternate" href="https://android.example.com/jetpack" />
    <author><name>Android Team</name></author>
    <published>2025-06-15T12:00:00Z</published>
  </entry>
</feed>
''';

void main() {
  group('RssParser', () {
    test('parses RSS 2.0 items with RFC-822 dates and strips HTML', () {
      final items = RssParser.parse(
        _rssFixture,
        platform: ContentPlatform.blog,
        sourceName: 'Test',
      );

      expect(items, hasLength(2));
      final first = items.first;
      expect(first.title, 'Flutter 4 released');
      expect(first.description, 'Big & bold release notes');
      expect(first.author, 'Jane Dev');
      expect(first.url, 'https://example.com/flutter-4');
      expect(first.thumbnailUrl, 'https://example.com/thumb.png');
      expect(first.publishedDate, DateTime.utc(2025, 7, 8, 10, 30));
      expect(first.platformSpecificData['source'], 'Test');

      // ISO date on second item
      expect(items[1].publishedDate, DateTime.utc(2025, 7, 1, 9));
    });

    test('parses Atom entries', () {
      final items = RssParser.parse(
        _atomFixture,
        platform: ContentPlatform.blog,
        sourceName: 'Android',
      );

      expect(items, hasLength(1));
      expect(items.first.title, 'Jetpack update');
      expect(items.first.author, 'Android Team');
      expect(items.first.url, 'https://android.example.com/jetpack');
      expect(items.first.publishedDate, DateTime.utc(2025, 6, 15, 12));
    });

    test('respects maxResults', () {
      final items = RssParser.parse(
        _rssFixture,
        platform: ContentPlatform.blog,
        maxResults: 1,
      );
      expect(items, hasLength(1));
    });

    test('metricsOf enriches items', () {
      final items = RssParser.parse(
        _rssFixture,
        platform: ContentPlatform.medium,
        metricsOf: (d) => {'readingTime': 7},
      );
      expect(items.first.readingTime, 7);
    });

    test('parseDate handles bad input', () {
      expect(RssParser.parseDate(null), isNull);
      expect(RssParser.parseDate(''), isNull);
      expect(RssParser.parseDate('not a date'), isNull);
    });
  });
}
