import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../../messaging/presentation/message_seller_sheet.dart';
import '../data/job_providers.dart';
import '../data/job_repository.dart';
import '../domain/job.dart';
import 'widgets/job_status_chip.dart';

String _date(DateTime? d) => d == null ? '—' : DateFormat('dd MMM yyyy').format(d);

/// One job: its details and budget, the actions its status allows, and every
/// bid on it. A pending bid can be accepted, which hires that seller.
class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({super.key, required this.jobId});

  final int jobId;

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  String _bidStatus = '';
  bool _busy = false;
  String? _error;
  AcceptResult? _hired;

  BidKey get _bidKey => (jobId: widget.jobId, status: _bidStatus);

  void _refresh() {
    ref.invalidate(jobDetailProvider(widget.jobId));
    ref.invalidate(bidFeedProvider);
    ref.invalidate(jobFeedProvider);
  }

  /// Runs [action]; the server's message (an invalid move, a hired job…) is
  /// shown as is, and the screen reloads so it matches the server either way.
  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on JobException catch (e) {
      _error = e.text;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
    }
    _refresh();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _move(List<JobStatus> steps) => _run(() async {
        for (final s in steps) {
          await ref.read(jobRepositoryProvider).update(widget.jobId, {'status': s.wire});
        }
      });

  Future<void> _confirm(String title, String text, String yes, String no, List<JobStatus> steps) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(no)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(yes)),
        ],
      ),
    );
    if (ok == true) await _move(steps);
  }

  Future<void> _accept(JobBid bid) async {
    int? tierId;
    if (bid.tiers.length > 1) {
      tierId = await showDialog<int>(context: context, builder: (context) => _TierDialog(bid: bid));
      if (tierId == null) return;
    }
    await _run(() async {
      _hired = await ref.read(jobRepositoryProvider).acceptBid(widget.jobId, bid.id, tierId: tierId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(jobDetailProvider(widget.jobId));
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text('Job', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => e is JobException && e.notFound
            ? const EmptyState(icon: Icons.work_outline_rounded, message: "We couldn't find that job.")
            : Center(child: TextButton(onPressed: _refresh, child: const Text('Could not load this job. Tap to retry.'))),
        data: _body,
      ),
    );
  }

  Widget _body(Job job) {
    final open = job.status == JobStatus.openForBidding;
    final draft = job.status == JobStatus.draft;
    final reopening = job.status == JobStatus.pending;
    final bids = ref.watch(bidFeedProvider(_bidKey));

    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(job.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              const SizedBox(width: 8),
              jobStatusChip(job.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              job.categoryName,
              'posted ${_date(job.createdAt)}',
              if (job.deliveryDays != null) 'needed within ${job.deliveryDays} ${job.deliveryDays == 1 ? 'day' : 'days'}',
              if (job.urgent) 'Urgent',
            ].join(' · '),
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Text(job.description),
          if (job.packageIncludes != null && job.packageIncludes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text.rich(TextSpan(children: [
              const TextSpan(text: 'Includes: ', style: TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: job.packageIncludes),
            ])),
          ],
          if (job.availableFrom != null || job.availableTo != null) ...[
            const SizedBox(height: 8),
            Text('Available: ${_date(job.availableFrom)} to ${_date(job.availableTo)}', style: const TextStyle(fontSize: 13)),
          ],
          const SizedBox(height: 14),
          const Text('Budget', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          if (job.activeTiers.isEmpty) const Text('No budget option is active.', style: TextStyle(fontSize: 13)),
          for (final t in job.activeTiers)
            Text('${priceText(t.price, t.priceType)}${t.description == null || t.description!.isEmpty ? '' : ' — ${t.description}'}', style: const TextStyle(fontSize: 13)),
          if (job.note != null && job.note!.isNotEmpty) _banner(job.note!, const Color(0xFFEFF8FF), const Color(0xFF175CD3)),
          if (_error != null) _banner(_error!, const Color(0xFFFEF3F2), const Color(0xFFB42318)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              if (job.status.canEdit)
                OutlinedButton(onPressed: _busy ? null : () => context.push('/jobs/${job.id}/edit'), child: const Text('Edit')),
              if (open) OutlinedButton(onPressed: _busy ? null : () => _move([JobStatus.draft]), child: const Text('Pause')),
              if (draft || reopening)
                ElevatedButton(
                  onPressed: _busy ? null : () => _move(draft ? [JobStatus.pending, JobStatus.openForBidding] : [JobStatus.openForBidding]),
                  child: const Text('Reopen'),
                ),
              if (job.status.canEdit)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _confirm('Cancel this job?', 'Every bid on it will be cancelled too, and this cannot be undone.', 'Yes, cancel the job', 'Keep it', [JobStatus.cancelled]),
                  style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                  child: const Text('Cancel job'),
                ),
              if (job.status == JobStatus.inProgress)
                ElevatedButton(
                  onPressed: _busy ? null : () => _confirm('Mark this job complete?', 'Do this only when the work is done.', 'Yes, it is complete', 'Not yet', [JobStatus.completed]),
                  child: const Text('Mark complete'),
                ),
            ],
          ),
          if (_hired != null) _hireCard(_hired!),
          if (job.acceptedBidderName != null && _hired == null)
            _banner('Hired: ${job.acceptedBidderName}', const Color(0xFFECFDF3), const Color(0xFF027A48)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text('Bids (${job.bidCount} placed)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
              DropdownButton<String>(
                value: _bidStatus,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: '', child: Text('Any status')),
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'accepted', child: Text('Accepted')),
                  DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                  DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                ],
                onChanged: (v) => setState(() => _bidStatus = v ?? ''),
              ),
            ],
          ),
          const SizedBox(height: 8),
          bids.when(
            loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
            error: (e, s) => TextButton(onPressed: () => ref.invalidate(bidFeedProvider(_bidKey)), child: const Text('Could not load the bids. Tap to retry.')),
            data: (page) {
              if (page.count == 0) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(_bidStatus.isEmpty ? 'No bids yet. Sellers who bid will show here.' : 'No bids with this status.', style: const TextStyle(color: Colors.black54)),
                );
              }
              return Column(
                children: [
                  for (final bid in page.results) _BidCard(bid: bid, canAccept: open && !_busy, onAccept: () => _accept(bid)),
                  if (page.hasMore) TextButton(onPressed: () => ref.read(bidFeedProvider(_bidKey).notifier).loadMore(), child: const Text('Load more')),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _hireCard(AcceptResult r) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFECFDF3), borderRadius: BorderRadius.circular(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${r.bidderName} is hired. Order #${r.orderId} is ${r.orderStatus.replaceAll('_', ' ')}, payable BDT ${r.payable.toStringAsFixed(0)} ৳. Every other pending bid was rejected.',
              style: const TextStyle(color: Color(0xFF027A48)),
            ),
          ],
        ),
      );

  Widget _banner(String text, Color bg, Color fg) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(color: fg)),
      );
}

class _BidCard extends ConsumerWidget {
  const _BidCard({required this.bid, required this.canAccept, required this.onAccept});

  final JobBid bid;
  final bool canAccept;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE7EBE9)), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: bid.bidderAvatar.isEmpty
                    ? Container(width: 30, height: 30, color: const Color(0xFFF2F4F3), child: const Icon(Icons.person_outline, size: 16))
                    : AppNetworkImage(url: bid.bidderAvatar, width: 30, height: 30),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(bid.bidderName, style: const TextStyle(fontWeight: FontWeight.w700))),
              bidStatusChip(bid.status),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => showMessageSellerSheet(context, ref, sellerId: bid.bidderId, sellerName: bid.bidderName),
              icon: const Icon(Icons.mail_outline_rounded, size: 16),
              label: const Text('Message seller'),
              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
          ),
          Text('Bid placed ${_date(bid.createdAt)}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
          if (bid.description != null && bid.description!.isNotEmpty) ...[const SizedBox(height: 6), Text(bid.description!)],
          const SizedBox(height: 6),
          for (final t in bid.tiers)
            Text(
              '${priceText(t.price, t.priceType)}${t.priceType == 'fixed' ? '' : ' × ${t.duration} = BDT ${t.total.toStringAsFixed(0)} ৳'}${t.description == null || t.description!.isEmpty ? '' : ' — ${t.description}'}${bid.acceptedTierId == t.id ? '  (hired option)' : ''}',
              style: const TextStyle(fontSize: 13),
            ),
          if (bid.proposedStart != null || bid.proposedEnd != null)
            Text('Proposed: ${_date(bid.proposedStart)} to ${_date(bid.proposedEnd)}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
          if (bid.status == BidStatus.pending && canAccept) ...[
            const SizedBox(height: 8),
            ElevatedButton(onPressed: onAccept, child: const Text('Accept')),
          ],
        ],
      ),
    );
  }
}

/// A bid with more than one price option: choose the one being accepted.
class _TierDialog extends StatefulWidget {
  const _TierDialog({required this.bid});

  final JobBid bid;

  @override
  State<_TierDialog> createState() => _TierDialogState();
}

class _TierDialogState extends State<_TierDialog> {
  int? _tier;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choose an option'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('This bid has more than one option. Choose the one you are accepting.'),
          RadioGroup<int>(
            groupValue: _tier,
            onChanged: (v) => setState(() => _tier = v),
            child: Column(
              children: [
                for (final t in widget.bid.tiers)
                  RadioListTile<int>(
                    contentPadding: EdgeInsets.zero,
                    value: t.id,
                    title: Text(
                      '${priceText(t.price, t.priceType)}${t.priceType == 'fixed' ? '' : ' × ${t.duration} = BDT ${t.total.toStringAsFixed(0)} ৳'}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
        TextButton(onPressed: _tier == null ? null : () => Navigator.pop(context, _tier), child: const Text('Accept this option')),
      ],
    );
  }
}
