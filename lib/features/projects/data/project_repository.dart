import '../domain/project.dart';

abstract class ProjectRepository {
  List<Project> get projects;
  void addProject(Project project);
}
