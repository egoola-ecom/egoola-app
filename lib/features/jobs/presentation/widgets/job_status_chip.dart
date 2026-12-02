import 'package:flutter/material.dart';

import '../../../orders/presentation/widgets/order_status_chip.dart';
import '../../domain/job.dart';

Color _jobColor(JobStatus s) => switch (s) {
      JobStatus.openForBidding => const Color(0xFF027A48),
      JobStatus.draft => const Color(0xFF667085),
      JobStatus.pending => const Color(0xFFB54708),
      JobStatus.inProgress => const Color(0xFF175CD3),
      JobStatus.completed => const Color(0xFF344054),
      JobStatus.cancelled => const Color(0xFFB42318),
      JobStatus.other => Colors.black54,
    };

Color _bidColor(BidStatus s) => switch (s) {
      BidStatus.pending => const Color(0xFFB54708),
      BidStatus.accepted => const Color(0xFF027A48),
      BidStatus.rejected => const Color(0xFF667085),
      BidStatus.cancelled => const Color(0xFFB42318),
      BidStatus.other => Colors.black54,
    };

StatusChip jobStatusChip(JobStatus s) => StatusChip(label: s.label, color: _jobColor(s));

StatusChip bidStatusChip(BidStatus s) => StatusChip(label: s.label, color: _bidColor(s));
