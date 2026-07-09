import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../commonWidgets/content_list_view.dart';
import '../../commonWidgets/feed_state_view.dart';
import '../../controllers/feed_controller.dart';
import '../../models/content_item.dart';
import '../../services/jobs_service.dart';

class JobsController extends FeedController {
  final JobsService _service = JobsService();

  @override
  Future<List<ContentItem>> fetch() => _service.fetchJobs();
}

class FreelanceController extends FeedController {
  final JobsService _service = JobsService();

  @override
  Future<List<ContentItem>> fetch() => _service.fetchFreelanceJobs();
}

class JobsPage extends StatelessWidget {
  const JobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final jobs = Get.put(JobsController());
    final freelance = Get.put(FreelanceController());
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Flutter Jobs'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Jobs'), Tab(text: 'Freelance')],
          ),
        ),
        body: TabBarView(
          children: [
            _JobsTab(controller: jobs),
            _JobsTab(controller: freelance),
          ],
        ),
      ),
    );
  }
}

class _JobsTab extends StatelessWidget {
  final FeedController controller;

  const _JobsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => FeedStateView(
        loading: controller.loading.value,
        error: controller.error.value,
        empty: controller.items.isEmpty,
        onRetry: controller.load,
        child: ContentListView(
          items: controller.items,
          onRefresh: controller.refreshItems,
          trailingBuilder: (item) {
            final location =
                item.platformSpecificData['location'] as String? ?? '';
            final salary =
                item.platformSpecificData['salary'] as String? ?? '';
            final label = [
              if (location.isNotEmpty) location,
              if (salary.isNotEmpty) salary,
            ].join(' · ');
            if (label.isEmpty) return const SizedBox.shrink();
            return Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.outline),
              ),
            );
          },
        ),
      ),
    );
  }
}
