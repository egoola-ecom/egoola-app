import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/data/mock_catalog_repository.dart';
import '../../../catalog/presentation/widgets/category_tile.dart';

/// The category grid — 4 columns, collapsed to the first 12 categories with
/// a "show more" chevron, matching production's mobile category section
/// (shown for whichever marketplace mode — Services or Products — is
/// currently active).
class CategoriesSection extends ConsumerStatefulWidget {
  const CategoriesSection({super.key});

  @override
  ConsumerState<CategoriesSection> createState() => _CategoriesSectionState();
}

class _CategoriesSectionState extends ConsumerState<CategoriesSection> {
  bool _expanded = false;
  static const _collapsedCount = 12;

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: categoriesAsync.when(
        data: (categories) {
          final showChevron = categories.length > _collapsedCount;
          final shown = _expanded || !showChevron ? categories : categories.take(_collapsedCount).toList();
          return Column(
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: shown.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final id = shown[index].id;
                  return CategoryTile(
                    category: shown[index],
                    onTap: () => context.push(
                      MockCatalogRepository.hasChildren(id) ? '/category-nav/$id' : '/category/$id',
                    ),
                  );
                },
              ),
              if (showChevron)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                          color: Colors.black54,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _collapsedCount,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 8,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (context, _) => const CategoryTileSkeleton(),
        ),
        error: (e, s) => const Center(child: Text('Could not load categories.')),
      ),
    );
  }
}
