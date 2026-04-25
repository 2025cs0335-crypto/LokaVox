import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/complaint_model.dart';
import '../utils/theme.dart';

class ComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final String currentUserId;
  final VoidCallback onUpvote;

  const ComplaintCard({
    super.key,
    required this.complaint,
    required this.currentUserId,
    required this.onUpvote,
  });

  Color _priorityColor() {
    switch (complaint.priority) {
      case ComplaintPriority.critical: return AppTheme.priorityHigh;
      case ComplaintPriority.high: return const Color(0xFFFF8C42);
      case ComplaintPriority.medium: return AppTheme.priorityMedium;
      case ComplaintPriority.low: return AppTheme.priorityLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUpvoted = complaint.upvotedBy.contains(currentUserId);
    final pColor = _priorityColor();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: complaint.priority == ComplaintPriority.critical
              ? pColor.withOpacity(0.4)
              : const Color(0xFF2A2A4A),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                // Priority badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: pColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: BoxDecoration(color: pColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Text(complaint.priorityLabel,
                        style: TextStyle(color: pColor,
                          fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Issue type chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(complaint.issueType,
                    style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
                ),
                const Spacer(),
                // Language badge
                Text(complaint.detectedLanguage.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.primary, fontSize: 10,
                    fontWeight: FontWeight.w600)),
              ],
            ),
          ),

          // Summary
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              complaint.summary,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),

          // Location + Dept
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                  color: AppTheme.textSecondary, size: 13),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    complaint.location,
                    style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.account_balance_outlined,
                  color: AppTheme.textSecondary, size: 13),
                const SizedBox(width: 4),
                Text(complaint.department.split(' ').first,
                  style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),

          // Image if available
          if (complaint.imageUrl != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: Image.network(
                complaint.imageUrl!,
                width: double.infinity,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ],

          // Merged complaints info
          if (complaint.mergedFrom.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  const Icon(Icons.merge_type,
                    color: AppTheme.secondary, size: 14),
                  const SizedBox(width: 5),
                  Text(
                    '${complaint.mergedFrom.length + 1} similar reports merged',
                    style: const TextStyle(
                      color: AppTheme.secondary, fontSize: 12,
                      fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

          // Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(
              children: [
                // Time
                Text(
                  timeago.format(complaint.createdAt),
                  style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12),
                ),
                const Spacer(),
                // Status chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(complaint.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    complaint.status.name.toUpperCase(),
                    style: TextStyle(
                      color: _statusColor(complaint.status),
                      fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
                // Upvote button
                GestureDetector(
                  onTap: hasUpvoted ? null : onUpvote,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: hasUpvoted
                          ? const LinearGradient(
                              colors: [AppTheme.primary, AppTheme.secondary])
                          : null,
                      color: hasUpvoted ? null : AppTheme.bgSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: hasUpvoted
                          ? null
                          : Border.all(color: const Color(0xFF2A2A4A)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasUpvoted ? Icons.thumb_up : Icons.thumb_up_outlined,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${complaint.upvoteCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.pending: return AppTheme.priorityMedium;
      case ComplaintStatus.inProgress: return AppTheme.primary;
      case ComplaintStatus.resolved: return AppTheme.priorityLow;
      case ComplaintStatus.rejected: return AppTheme.priorityHigh;
    }
  }
}
