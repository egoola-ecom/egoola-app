import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/catalog_providers.dart';
import '../../data/mock_catalog_repository.dart';
import '../../domain/service_category.dart';

/// Opens the Category browse sheet — the mobile equivalent of production's
/// "Category" bottom-nav button, which slides open a list of categories to
/// jump into instead of navigating to its own page.
Future<void> showCategoryDrawer(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const _CategoryDrawerSheet(),
  );
}

class _CategoryDrawerSheet extends ConsumerWidget {
  const _CategoryDrawerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  Text('Browse Categories', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: categoriesAsync.when(
                data: (categories) => ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: categories.length,
                  separatorBuilder: (context, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _CategoryRow(category: categories[index]),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => const Center(child: Text('Could not load categories.')),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});

  final ServiceCategory category;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(category.name),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        Navigator.of(context).pop();
        final id = category.id;
        context.push(MockCatalogRepository.hasChildren(id) ? '/category-nav/$id' : '/category/$id');
      },
    );
  }
}
