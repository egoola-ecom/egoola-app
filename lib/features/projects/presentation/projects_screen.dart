import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/project_providers.dart';
import '../domain/project.dart';

/// "Switch to Projects" — a public, guest-browsable board of buyer-posted
/// needs that sellers apply to (`SellerBuyerController@index`,
/// `route('switchuser', 'Projects')`, gated feed rendered by
/// `LoadMoreService` on `saler_post == 0` rows).
///
/// Production's own card shows an "Apply" link so a seller can bid on the
/// need (`BidController`). This app has no seller role at all — applying to
/// a project is something only the separate seller app can do — so that
/// action is left off the card entirely; a buyer here can post and browse
/// projects, not apply to them.
class ProjectsScreen extends ConsumerWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text('Projects'),
      ),
      body: projects.isEmpty
          ? const EmptyState(icon: Icons.work_outline_rounded, message: 'No projects posted yet.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              itemCount: projects.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _ProjectCard(project: projects[index]),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/profile/projects/post'),
        icon: const Icon(Icons.add),
        label: const Text('Post a Project'),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM, y');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE7EBE9)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(project.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              if (project.urgent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: const Text('Urgent', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text('${project.category} • ${project.thana}, ${project.district}', style: const TextStyle(color: Colors.black54, fontSize: 12.5)),
          const SizedBox(height: 8),
          Text(project.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(height: 1.35)),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'BDT ${project.totalAmount.toStringAsFixed(0)} ৳${project.priceType == ProjectPriceType.hourly ? ' total' : ''}',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primaryGreen),
              ),
              const Spacer(),
              Text('Posted ${dateFormat.format(project.postedAt)}', style: const TextStyle(color: Colors.black38, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
