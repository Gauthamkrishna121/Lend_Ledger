import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../models/loan.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  factory StatusBadge.active() => const StatusBadge(
        label: 'Active',
        color: AppColors.successGreen,
      );

  factory StatusBadge.inactive() => const StatusBadge(
        label: 'Inactive',
        color: AppColors.secondaryText,
      );

  factory StatusBadge.overdue() => const StatusBadge(
        label: 'Overdue',
        color: AppColors.dangerRed,
      );

  factory StatusBadge.closed() => const StatusBadge(
        label: 'Closed',
        color: AppColors.secondaryText,
      );

  factory StatusBadge.fromLoanStatus(LoanStatus status) {
    switch (status) {
      case LoanStatus.active:
        return StatusBadge.active();
      case LoanStatus.overdue:
        return StatusBadge.overdue();
      case LoanStatus.closed:
        return StatusBadge.closed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
