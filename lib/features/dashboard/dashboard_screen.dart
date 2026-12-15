import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/data/sample_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/models/loan.dart';
import '../../shared/widgets/metric_card.dart';
import '../../shared/widgets/status_badge.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onNavigateToPeople,
  });

  final VoidCallback onNavigateToPeople;

  @override
  Widget build(BuildContext context) {
    final loans = SampleData.loans;
    final activeLoans =
        loans.where((l) => l.status != LoanStatus.closed).toList();
    final overdueLoans =
        loans.where((l) => l.status == LoanStatus.overdue).toList();

    final totalDisbursed = loans.fold<Decimal>(
      Decimal.zero,
      (sum, l) => sum + l.principalAmount,
    );
    final totalOutstandingPrincipal = activeLoans.fold<Decimal>(
      Decimal.zero,
      (sum, l) => sum + l.outstandingPrincipal,
    );
    final principalCollected = totalDisbursed - totalOutstandingPrincipal;
    final interestAccrued = loans.fold<Decimal>(
      Decimal.zero,
      (sum, l) => sum + l.accruedInterest,
    );
    final interestCollected = loans.fold<Decimal>(
      Decimal.zero,
      (sum, l) => sum + l.interestCollected,
    );
    final interestReceivable = interestAccrued - interestCollected;

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LendLedger'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: const Text('Sample Data'),
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quick Actions
          Text('Quick Actions', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.person_add_alt_1,
                  label: 'New Borrower',
                  onTap: onNavigateToPeople,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.add_card,
                  label: 'New Loan',
                  onTap: () => _showComingSoon(context, 'Create Loan (Phase 3)'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.payments_outlined,
                  label: 'Record Payment',
                  onTap: () =>
                      _showComingSoon(context, 'Record Repayment (Phase 4)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Primary Portfolio Summary
          Text('Portfolio Summary (All Time)', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          MetricCard(
            label: 'Total Outstanding Principal',
            value: CurrencyFormatter.format(totalOutstandingPrincipal),
            subtitle: '${activeLoans.length} active loans',
            valueColor: AppColors.primaryNavy,
            icon: Icons.account_balance_wallet_outlined,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Principal Disbursed',
                  value: CurrencyFormatter.format(totalDisbursed),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Principal Collected',
                  value: CurrencyFormatter.format(principalCollected),
                  valueColor: AppColors.successGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Interest Accrued',
                  value: CurrencyFormatter.format(interestAccrued),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Interest Collected',
                  value: CurrencyFormatter.format(interestCollected),
                  valueColor: AppColors.successGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MetricCard(
            label: 'Interest Receivable',
            value: CurrencyFormatter.format(interestReceivable),
            valueColor: AppColors.warningAmber,
            icon: Icons.schedule,
          ),
          const SizedBox(height: 24),

          // Overdue Collections
          Text('Pending & Overdue Collections', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          if (overdueLoans.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No overdue loans right now.'),
              ),
            )
          else
            ...overdueLoans.map(
              (loan) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(loan.borrowerName,
                                  style: textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(
                                'Loan ${loan.loanId} • Due ${DateFormat('dd MMM yyyy').format(loan.dueDate)}',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.format(loan.totalDue),
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.dangerRed,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusBadge.overdue(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),

          // Recent Transactions
          Text('Recent Transactions', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          ...SampleData.recentTransactions.map(
            (txn) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(txn.borrowerName,
                                style: textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              '${txn.paymentMethod} • ${DateFormat('dd MMM yyyy').format(txn.transactionDate)}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '+ ${CurrencyFormatter.format(txn.amount)}',
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.successGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature will be added in the next phase.')),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.cardBackground,
        minimumSize: const Size(48, 68),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: AppColors.primaryNavy),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.primaryNavy,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
