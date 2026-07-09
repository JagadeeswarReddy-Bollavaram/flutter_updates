import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/content_item.dart';

/// Refreshable card list for [ContentItem]s; taps open the item URL.
class ContentListView extends StatelessWidget {
  final List<ContentItem> items;
  final Future<void> Function() onRefresh;
  final Widget Function(ContentItem)? trailingBuilder;

  const ContentListView({
    required this.items,
    required this.onRefresh,
    this.trailingBuilder,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        itemBuilder: (context, index) =>
            _ContentCard(item: items[index], trailingBuilder: trailingBuilder),
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  final ContentItem item;
  final Widget Function(ContentItem)? trailingBuilder;

  const _ContentCard({required this.item, this.trailingBuilder});

  Future<void> _open() async {
    final url = item.url;
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final source = item.platformSpecificData['source'] as String?;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _open,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.platformIcon,
                      size: 20, color: item.platformColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (item.description?.isNotEmpty ?? false) ...[
                const SizedBox(height: 8),
                Text(
                  item.description!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        if (source != null && source.isNotEmpty) source,
                        if (item.author?.isNotEmpty ?? false) item.author!,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                  ),
                  if (trailingBuilder != null) trailingBuilder!(item),
                  const SizedBox(width: 8),
                  Text(
                    item.formattedDate,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
