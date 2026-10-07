import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_providers.dart';
import '../../catalog/domain/listing.dart';
import '../../catalog/domain/service_category.dart';
import '../domain/project.dart';
import 'mock_project_repository.dart';
import 'project_repository.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) => MockProjectRepository());

/// The public Projects board, as a plain synchronous list — same reasoning
/// as `cartItemsProvider`/`ordersProvider`: this is local state, not a
/// network fetch.
class ProjectsNotifier extends Notifier<List<Project>> {
  late final ProjectRepository _repository;

  @override
  List<Project> build() {
    _repository = ref.watch(projectRepositoryProvider);
    return _repository.projects;
  }

  void post(Project project) {
    _repository.addProject(project);
    state = _repository.projects;
  }
}

final projectsProvider = NotifierProvider<ProjectsNotifier, List<Project>>(ProjectsNotifier.new);

/// Service categories for the "Post a Project" form's Category dropdown.
/// Deliberately independent of [marketplaceModeProvider] — posting a
/// project is always a Services-side action in production
/// (`ServiceGrand::orderBy('name')`), regardless of which marketplace the
/// buyer happens to be browsing when they open the form.
final projectCategoriesProvider = FutureProvider<List<ServiceCategory>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchCategories(ListingKind.service);
});
