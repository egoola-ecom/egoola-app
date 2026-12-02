import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../data/job_providers.dart';
import '../domain/job.dart';
import 'widgets/job_status_chip.dart';

/// "My Jobs": the buyer's own jobs, newest first, with a status filter, a
/// search box and Load more.
class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({super.key});

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> {
  final _search = TextEditingController();
  String _status = '';
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  JobFilter get _filter => (status: _status, search: _query);

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(jobFeedProvider(_filter));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text('My Jobs'),
        actions: [
          TextButton.icon(onPressed: () => context.push('/jobs/post'), icon: const Icon(Icons.add), label: const Text('Post a job')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(hintText: 'Search my jobs', prefixIcon: Icon(Icons.search)),
                    onSubmitted: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _status,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: '', child: Text('Any status')),
                    DropdownMenuItem(value: 'open_for_bidding', child: Text('Open for bids')),
                    DropdownMenuItem(value: 'draft', child: Text('Paused')),
                    DropdownMenuItem(value: 'in_progress', child: Text('In progress')),
                    DropdownMenuItem(value: 'completed', child: Text('Completed')),
                    DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? ''),
                ),
              ],
            ),
          ),
          Expanded(
            child: async.when(
              data: (page) {
                if (page.results.isEmpty) {
                  return EmptyState(
                    icon: Icons.work_outline_rounded,
                    message: (_status.isEmpty && _query.isEmpty) ? "You haven't posted a job yet." : 'No jobs match.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(jobFeedProvider(_filter)),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: page.results.length + (page.hasMore ? 1 : 0),
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == page.results.length) {
                        return Center(
                          child: TextButton(onPressed: () => ref.read(jobFeedProvider(_filter).notifier).loadMore(), child: const Text('Load more')),
                        );
                      }
                      return _JobCard(job: page.results[index]);
                    },
                  ),
                );
              },
              loading: () => ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  SkeletonBox(width: double.infinity, height: 90, borderRadius: 12),
                  SizedBox(height: 12),
                  SkeletonBox(width: double.infinity, height: 90, borderRadius: 12),
                ],
              ),
              error: (e, s) => Center(
                child: TextButton(onPressed: () => ref.invalidate(jobFeedProvider(_filter)), child: const Text('Could not load your jobs. Tap to retry.')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job});

  final JobSummary job;

  @override
  Widget build(BuildContext context) {
    final created = job.createdAt == null ? '' : DateFormat('dd/MM/yyyy').format(job.createdAt!);
    return InkWell(
      onTap: () => context.push('/jobs/${job.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE7EBE9)), borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(job.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
                const SizedBox(width: 8),
                jobStatusChip(job.status),
              ],
            ),
            const SizedBox(height: 4),
            Text('${job.categoryName} · posted $created', style: const TextStyle(color: Colors.black54, fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(job.budgetText ?? 'No budget', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                Text('${job.bidCount} ${job.bidCount == 1 ? 'bid' : 'bids'}', style: const TextStyle(color: Colors.black54, fontSize: 12.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
