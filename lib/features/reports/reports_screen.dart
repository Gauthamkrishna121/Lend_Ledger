import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/lend_ledger_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/models/loan.dart';
import '../../shared/models/transaction_item.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = context.watch<LendLedgerState>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: AppColors.primaryNavy),
              SizedBox(width: 8),
              Text('Reports'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_alt_outlined),
              onPressed: () {},
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Collections'),
              Tab(text: 'Loans'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Collection This Month',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  CurrencyFormatter.format(
                                    state.totalCollected,
                                  ),
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryNavy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.loans.isEmpty ? 'No data yet' : 'Live',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.successGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const _MiniBarChart(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        _SummaryTile(
                          icon: Icons.account_balance_wallet_outlined,
                          iconColor: AppColors.primaryNavy,
                          label: 'Total Disbursed',
                          value: CurrencyFormatter.format(state.totalDisbursed),
                        ),
                        const Divider(height: 1),
                        _SummaryTile(
                          icon: Icons.check_circle_outline,
                          iconColor: AppColors.successGreen,
                          label: 'Total Collected',
                          value: CurrencyFormatter.format(state.totalCollected),
                        ),
                        const Divider(height: 1),
                        _SummaryTile(
                          icon: Icons.warning_amber_rounded,
                          iconColor: AppColors.warningAmber,
                          label: 'Outstanding Principal',
                          value:
                              CurrencyFormatter.format(state.totalOutstanding),
                        ),
                        const Divider(height: 1),
                        _SummaryTile(
                          icon: Icons.error_outline,
                          iconColor: AppColors.dangerRed,
                          label: 'Overdue Loans',
                          value: '${state.overdueLoanCount}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Exporting report...'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Export Report'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryNavy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const _MonthlyCollectionsTab(),
            const Center(child: Text('Loans breakdown coming soon')),
          ],
        ),
      ),
    );
  }
}

class _MiniBarChart extends StatelessWidget {
  const _MiniBarChart();

  @override
  Widget build(BuildContext context) {
    const heights = [16.0, 22.0, 28.0, 34.0, 42.0, 50.0];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: heights
          .map(
            (h) => Container(
              width: 8,
              height: h,
              margin: const EdgeInsets.only(left: 4),
              decoration: BoxDecoration(
                color: AppColors.successGreen,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(label),
      trailing: Text(
        value,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
      ),
    );
  }
}

class _MonthlyCollectionsTab extends StatefulWidget {
  const _MonthlyCollectionsTab();

  @override
  State<_MonthlyCollectionsTab> createState() => _MonthlyCollectionsTabState();
}

class _MonthlyCollectionsTabState extends State<_MonthlyCollectionsTab> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LendLedgerState>();
    final now = DateTime.now();
    final paidLoanIds = state.transactions
        .where(
          (t) =>
              t.type == TransactionType.repayment &&
              t.transactionDate.year == now.year &&
              t.transactionDate.month == now.month,
        )
        .map((t) => t.loanId)
        .toSet();

    final activeLoans =
        state.loans.where((l) => l.status != LoanStatus.closed).toList();
    final filtered = activeLoans.where((l) {
      final isPaid = paidLoanIds.contains(l.loanId);
      if (_filter == 'Paid') return isPaid;
      if (_filter == 'Unpaid') return !isPaid;
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: ['All', 'Paid', 'Unpaid'].map((label) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: _filter == label,
                  onSelected: (_) => setState(() => _filter = label),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No loans in this category'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final loan = filtered[index];
                    final isPaid = paidLoanIds.contains(loan.loanId);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          '${loan.borrowerName} • #${loan.loanId}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Outstanding: ${CurrencyFormatter.format(loan.outstandingPrincipal)}',
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: (isPaid
                                    ? AppColors.successGreen
                                    : AppColors.dangerRed)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isPaid ? 'Paid' : 'Unpaid',
                            style: TextStyle(
                              color: isPaid
                                  ? AppColors.successGreen
                                  : AppColors.dangerRed,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
