import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/catalog_providers.dart';
import '../data/mock_catalog_repository.dart';
import '../domain/service_category.dart';
import 'widgets/category_tile.dart';

/// Production's Grand → Parent category picker (`common/productCategory.blade.php`):
/// a left column of sibling categories and a right column showing whichever
/// one is selected's subcategories, swapping live as the left selection
/// changes. Reached only for a category that [MockCatalogRepository.hasChildren] —
/// a leaf category skips this screen and opens [CategoryListingScreen]
/// directly, on every entry point (Home grid, category drawer, bottom nav).
///
/// Selecting a right-hand subcategory that itself has children pushes
/// another instance of this same screen one level deeper (its children
/// become the new left column); a leaf subcategory opens the listing feed.
class CategoryNavigationScreen extends ConsumerStatefulWidget {
  const CategoryNavigationScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<CategoryNavigationScreen> createState() => _CategoryNavigationScreenState();
}

class _CategoryNavigationScreenState extends ConsumerState<CategoryNavigationScreen> {
  late String _selectedId = widget.categoryId;

  void _openChild(ServiceCategory child) {
    if (MockCatalogRepository.hasChildren(child.id)) {
      context.push('/category-nav/${child.id}');
    } else {
      context.push('/category/${child.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final siblings = ref.watch(categorySiblingsProvider(widget.categoryId));
    final children = ref.watch(categoryChildrenProvider(_selectedId));

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 104,
            child: ColoredBox(
              color: const Color(0xFFF7F7F7),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: siblings.length,
                itemBuilder: (context, index) {
                  final sibling = siblings[index];
                  final isSelected = sibling.id == _selectedId;
                  return InkWell(
                    onTap: () => setState(() => _selectedId = sibling.id),
                    child: Container(
                      color: isSelected ? Colors.white : Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                      child: Column(
                        children: [
                          Icon(
                            iconForCategory(sibling.iconKey),
                            size: 22,
                            color: isSelected ? const Color(0xFF1BAE5C) : Colors.black54,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sibling.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.15,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? const Color(0xFF1BAE5C) : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: children.isEmpty
                ? _NoSubcategories(categoryId: _selectedId)
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: children.length,
                    separatorBuilder: (context, _) => const Divider(height: 1, indent: 16),
                    itemBuilder: (context, index) {
                      final child = children[index];
                      final hasGrandchildren = MockCatalogRepository.hasChildren(child.id);
                      return ListTile(
                        leading: Icon(iconForCategory(child.iconKey), color: const Color(0xFF1BAE5C)),
                        title: Text(child.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                        trailing: hasGrandchildren ? const Icon(Icons.chevron_right_rounded, color: Colors.black38) : null,
                        onTap: () => _openChild(child),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _NoSubcategories extends StatelessWidget {
  const _NoSubcategories({required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final category = MockCatalogRepository.findCategory(categoryId);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.category_outlined, size: 40, color: Colors.black26),
            const SizedBox(height: 12),
            Text(
              '${category.name} has no further subcategories.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.push('/category/$categoryId'),
              child: const Text('View Listings'),
            ),
          ],
        ),
      ),
    );
  }
}
