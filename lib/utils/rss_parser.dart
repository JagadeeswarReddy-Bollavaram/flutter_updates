import 'package:xml/xml.dart' as xml;

import '../models/content_item.dart';

/// Parses RSS 2.0 (`<item>`) and Atom (`<entry>`) feeds into [ContentItem]s.
class RssParser {
  static List<ContentItem> parse(
    String xmlContent, {
    required ContentPlatform platform,
    ContentType type = ContentType.post,
    String? sourceName,
    int maxResults = 30,
    Map<String, dynamic> Function(String? description)? metricsOf,
  }) {
    final items = <ContentItem>[];
    final document = xml.XmlDocument.parse(xmlContent);

    // RSS 2.0
    for (final item in document.findAllElements('item')) {
      final link = item.getElement('link')?.innerText.trim() ?? '';
      final description =
          _stripHtml(item.getElement('description')?.innerText);
      items.add(ContentItem(
        id: link.hashCode.toString(),
        title: item.getElement('title')?.innerText.trim() ?? '',
        description: description,
        metrics: metricsOf?.call(description) ?? const {},
        author: item.getElement('dc:creator')?.innerText ??
            item.getElement('author')?.innerText,
        publishedDate: parseDate(item.getElement('pubDate')?.innerText),
        url: link,
        platform: platform,
        type: type,
        thumbnailUrl: _mediaUrl(item),
        platformSpecificData: {if (sourceName != null) 'source': sourceName},
      ));
      if (items.length >= maxResults) return items;
    }

    // Atom
    for (final entry in document.findAllElements('entry')) {
      final linkEl = entry.findElements('link').where((l) {
        final rel = l.getAttribute('rel');
        return rel == null || rel == 'alternate';
      });
      final link = linkEl.isNotEmpty
          ? (linkEl.first.getAttribute('href') ?? '')
          : '';
      final description = _stripHtml(entry.getElement('summary')?.innerText ??
          entry.getElement('content')?.innerText);
      items.add(ContentItem(
        id: link.hashCode.toString(),
        title: entry.getElement('title')?.innerText.trim() ?? '',
        description: description,
        metrics: metricsOf?.call(description) ?? const {},
        author: entry.getElement('author')?.getElement('name')?.innerText,
        publishedDate: parseDate(entry.getElement('published')?.innerText ??
            entry.getElement('updated')?.innerText),
        url: link,
        platform: platform,
        type: type,
        thumbnailUrl: _mediaUrl(entry),
        platformSpecificData: {if (sourceName != null) 'source': sourceName},
      ));
      if (items.length >= maxResults) return items;
    }

    return items;
  }

  static String? _mediaUrl(xml.XmlElement item) {
    for (final tag in ['media:content', 'media:thumbnail', 'enclosure']) {
      final els = item.findElements(tag);
      if (els.isNotEmpty) {
        final url = els.first.getAttribute('url');
        if (url != null && url.isNotEmpty) return url;
      }
    }
    return null;
  }

  static String? _stripHtml(String? html) {
    if (html == null || html.isEmpty) return null;
    final text = html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return text.isEmpty ? null : text;
  }

  static const _months = {
    'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
    'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12,
  };

  /// Handles ISO-8601 and RFC-822 ("Tue, 08 Jul 2025 10:00:00 GMT") dates.
  static DateTime? parseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final value = raw.trim();
    final iso = DateTime.tryParse(value);
    if (iso != null) return iso;

    final match = RegExp(
            r'(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2})(?::(\d{2}))?')
        .firstMatch(value);
    if (match == null) return null;
    final month = _months[match.group(2)];
    if (month == null) return null;
    return DateTime.utc(
      int.parse(match.group(3)!),
      month,
      int.parse(match.group(1)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.parse(match.group(6) ?? '0'),
    );
  }
}
