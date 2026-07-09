import 'package:get/get.dart';

import '../models/content_item.dart';

/// Base controller for feed pages: load / refresh / error handling.
abstract class FeedController extends GetxController {
  final RxBool loading = true.obs;
  final RxnString error = RxnString();
  final RxList<ContentItem> items = <ContentItem>[].obs;

  Future<List<ContentItem>> fetch();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      items.assignAll(await fetch());
    } catch (e) {
      error.value = 'Could not load content. Check your connection.';
    } finally {
      loading.value = false;
    }
  }

  Future<void> refreshItems() async {
    error.value = null;
    try {
      items.assignAll(await fetch());
    } catch (_) {
      // Keep showing stale items on pull-to-refresh failure.
      if (items.isEmpty) {
        error.value = 'Could not load content. Check your connection.';
      }
    }
  }
}
