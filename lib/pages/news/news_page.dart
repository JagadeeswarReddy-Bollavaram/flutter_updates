import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../commonWidgets/content_list_view.dart';
import '../../commonWidgets/feed_state_view.dart';
import '../../controllers/feed_controller.dart';
import '../../models/content_item.dart';
import '../../services/news_service.dart';

class NewsController extends FeedController {
  final NewsService _service = NewsService();

  @override
  Future<List<ContentItem>> fetch() => _service.fetchFlutterNews();
}

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NewsController());
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter News')),
      body: Obx(
        () => FeedStateView(
          loading: controller.loading.value,
          error: controller.error.value,
          empty: controller.items.isEmpty,
          onRetry: controller.load,
          child: ContentListView(
            items: controller.items,
            onRefresh: controller.refreshItems,
          ),
        ),
      ),
    );
  }
}
