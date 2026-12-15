import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/data/sample_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/models/borrower.dart';
import '../../shared/models/loan.dart';
import '../../shared/widgets/status_badge.dart';

class BorrowerProfileScreen extends StatelessWidget {
  const BorrowerProfileScreen({
    super.key,
    required this.borrower,
  });

  final Borrower borrower;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final borrowerLoans = SampleData.loans
        .where((l) => l.borrowerId == borrower.borrowerId)
        .toList();
    final activeLoans =
        borrowerLoans.where((l) => l.status != LoanStatus.closed).toList();
    final previousLoans =
        borrowerLoans.where((l) => l.status == LoanStatus.closed).toList();
    final payments = SampleData.recentTransactions
        .where((t) => t.borrowerId == borrower.borrowerId)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(borrower.fullName),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Personal Details Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Personal Details', style: textTheme.titleLarge),
                      borrower.status == BorrowerStatus.active
                          ? StatusBadge.active()
                          : StatusBadge.inactive(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(label: 'Mobile', value: borrower.phoneNumber),
                  if (borrower.address != null)
                    _InfoRow(label: 'Address', value: borrower.address!),
                  if (borrower.notes != null)
                    _InfoRow(label: 'Notes', value: borrower.notes!),
                  const Divider(height: 24, color: AppColors.border),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Outstanding', style: textTheme.titleMedium),
                      Text(
                        CurrencyFormatter.format(borrower.outstandingBalance),
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.primaryNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Active Loans
          Text('Active Loans (${activeLoans.length})',
              style: textTheme.titleLarge),
          const SizedBox(height: 12),
          if (activeLoans.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No active loans.'),
              ),
            )
          else
            ...activeLoans.map((loan) => _LoanSummaryCard(loan: loan)),
          const SizedBox(height: 24),

          // Previous Loans
          if (previousLoans.isNotEmpty) ...[
            Text('Previous Loans (${previousLoans.length})',
                style: textTheme.titleLarge),
            const SizedBox(height: 12),
            ...previousLoans.map((loan) => _LoanSummaryCard(loan: loan)),
            const SizedBox(height: 24),
          ],

          // Payment History
          Text('Payment History', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          if (payments.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No payments recorded yet.'),
              ),
            )
          else
            ...payments.map(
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
                              Text(
                                '${txn.paymentMethod} • ${txn.loanId}',
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('dd MMM yyyy')
                                    .format(txn.transactionDate),
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(txn.amount),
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
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value, style: textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _LoanSummaryCard extends StatelessWidget {
  const _LoanSummaryCard({required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(loan.loanId, style: textTheme.titleMedium),
                  switch (loan.status) {
                    LoanStatus.active => StatusBadge.active(),
                    LoanStatus.overdue => StatusBadge.overdue(),
                    LoanStatus.closed => StatusBadge.closed(),
                  },
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Principal: ${CurrencyFormatter.format(loan.principalAmount)} • ${loan.interestRate}% ${loan.interestPeriod}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Outstanding Principal', style: textTheme.bodyMedium),
                  Text(
                    CurrencyFormatter.format(loan.outstandingPrincipal),
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
