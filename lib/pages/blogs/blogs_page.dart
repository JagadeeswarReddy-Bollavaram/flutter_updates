import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../commonWidgets/content_list_view.dart';
import '../../commonWidgets/feed_state_view.dart';
import '../../controllers/feed_controller.dart';
import '../../models/content_item.dart';
import '../../services/blogs_service.dart';

class BlogsController extends FeedController {
  final BlogsService _service = BlogsService();
  final RxnString sourceFilter = RxnString();

  @override
  Future<List<ContentItem>> fetch() => _service.fetchBlogs();

  List<ContentItem> get visibleItems => sourceFilter.value == null
      ? items
      : items
          .where((i) =>
              i.platformSpecificData['source'] == sourceFilter.value)
          .toList();
}

class BlogsPage extends StatelessWidget {
  const BlogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BlogsController());
    return Scaffold(
      appBar: AppBar(title: const Text('Blogs')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: Obx(
              () => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: controller.sourceFilter.value == null,
                      onSelected: (_) => controller.sourceFilter.value = null,
                    ),
                  ),
                  ...BlogsService.feeds.keys.map(
                    (source) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(source),
                        selected: controller.sourceFilter.value == source,
                        onSelected: (_) =>
                            controller.sourceFilter.value = source,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(
              () => FeedStateView(
                loading: controller.loading.value,
                error: controller.error.value,
                empty: controller.visibleItems.isEmpty,
                onRetry: controller.load,
                child: ContentListView(
                  items: controller.visibleItems,
                  onRefresh: controller.refreshItems,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
