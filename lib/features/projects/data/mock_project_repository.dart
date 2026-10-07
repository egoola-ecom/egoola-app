import '../domain/project.dart';
import 'project_repository.dart';

/// Seeds a couple of other buyers' posted projects so the Projects board
/// isn't empty on first run — production's board is a shared, public feed,
/// not something that starts out blank for a new visitor.
class MockProjectRepository implements ProjectRepository {
  final List<Project> _projects = [
    Project(
      id: 'project_seed_1',
      title: 'Need a 3-bedroom flat deep cleaned before move-in',
      district: 'Dhaka',
      thana: 'Thana 1',
      category: 'Cleaning Service',
      startDate: DateTime.now().add(const Duration(days: 3)),
      endDate: DateTime.now().add(const Duration(days: 3, hours: 4)),
      priceType: ProjectPriceType.fixed,
      amount: 4500,
      description: 'Looking for an experienced cleaning team to deep clean a 3-bedroom flat, including kitchen and bathrooms, before we move in next week.',
      urgent: true,
      postedAt: DateTime.now().subtract(const Duration(hours: 6)),
      postedByMe: false,
    ),
    Project(
      id: 'project_seed_2',
      title: 'Need a logo and brand card designed for a new shop',
      district: 'Chattogram',
      thana: 'Thana 2',
      category: 'Art & Design',
      startDate: DateTime.now().add(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 10)),
      priceType: ProjectPriceType.hourly,
      amount: 300,
      hours: 8,
      description: 'Opening a small retail shop and need a simple, modern logo plus a matching business card design. Open to seeing a few concepts first.',
      urgent: false,
      postedAt: DateTime.now().subtract(const Duration(days: 1)),
      postedByMe: false,
    ),
  ];

  @override
  List<Project> get projects => List.unmodifiable(_projects.reversed);

  @override
  void addProject(Project project) => _projects.add(project);
}
