import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../commonWidgets/content_list_view.dart';
import '../../commonWidgets/feed_state_view.dart';
import '../../controllers/feed_controller.dart';
import '../../models/content_item.dart';
import '../../services/hn_service.dart';

class DiscussionsController extends FeedController {
  final HnService _service = HnService();
  final RxBool hiring = false.obs;

  @override
  Future<List<ContentItem>> fetch() =>
      _service.fetchDiscussions(hiring: hiring.value);

  void setHiring(bool value) {
    hiring.value = value;
    load();
  }
}

class DiscussionsPage extends StatelessWidget {
  const DiscussionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DiscussionsController());
    return Scaffold(
      appBar: AppBar(title: const Text('Discussions')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Obx(
              () => Row(
                children: [
                  ChoiceChip(
                    label: const Text('Stories'),
                    selected: !controller.hiring.value,
                    onSelected: (_) => controller.setHiring(false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Who is hiring'),
                    selected: controller.hiring.value,
                    onSelected: (_) => controller.setHiring(true),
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
                empty: controller.items.isEmpty,
                onRetry: controller.load,
                child: ContentListView(
                  items: controller.items,
                  onRefresh: controller.refreshItems,
                  trailingBuilder: (item) => Text(
                    '▲ ${item.likes}  💬 ${item.comments}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.outline),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
