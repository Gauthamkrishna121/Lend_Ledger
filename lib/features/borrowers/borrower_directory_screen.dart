import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/lend_ledger_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/models/borrower.dart';
import '../../shared/widgets/status_badge.dart';
import 'borrower_profile_screen.dart';

enum _BorrowerFilter { all, active, inactive }

class BorrowerDirectoryScreen extends StatefulWidget {
  const BorrowerDirectoryScreen({super.key});

  @override
  State<BorrowerDirectoryScreen> createState() =>
      _BorrowerDirectoryScreenState();
}

class _BorrowerDirectoryScreenState extends State<BorrowerDirectoryScreen> {
  String _searchQuery = '';
  _BorrowerFilter _filter = _BorrowerFilter.all;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final borrowers = context.watch<LendLedgerState>().borrowers;
    final filteredBorrowers = borrowers.where((b) {
      final matchesFilter = switch (_filter) {
        _BorrowerFilter.all => true,
        _BorrowerFilter.active => b.status == BorrowerStatus.active,
        _BorrowerFilter.inactive => b.status == BorrowerStatus.inactive,
      };
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          b.fullName.toLowerCase().contains(q) ||
          b.phoneNumber.toLowerCase().contains(q);
      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrowers'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Add Borrower will be added in Phase 2.')),
          );
        },
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Borrower'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Search by name or mobile number',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                _FilterChipButton(
                  label: 'All',
                  selected: _filter == _BorrowerFilter.all,
                  onTap: () => setState(() => _filter = _BorrowerFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Active',
                  selected: _filter == _BorrowerFilter.active,
                  onTap: () => setState(() => _filter = _BorrowerFilter.active),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Inactive',
                  selected: _filter == _BorrowerFilter.inactive,
                  onTap: () =>
                      setState(() => _filter = _BorrowerFilter.inactive),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredBorrowers.isEmpty
                ? Center(
                    child: Text(
                      'No matching borrowers found.',
                      style: textTheme.bodyLarge
                          ?.copyWith(color: AppColors.secondaryText),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: filteredBorrowers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final borrower = filteredBorrowers[index];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    BorrowerProfileScreen(borrower: borrower),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              borrower.fullName,
                                              style: textTheme.titleMedium,
                                            ),
                                          ),
                                          borrower.status ==
                                                  BorrowerStatus.active
                                              ? StatusBadge.active()
                                              : StatusBadge.inactive(),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        borrower.phoneNumber,
                                        style: textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Active Loans: ${borrower.activeLoanCount}',
                                            style: textTheme.bodySmall?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            CurrencyFormatter.format(
                                                borrower.outstandingBalance),
                                            style:
                                                textTheme.titleMedium?.copyWith(
                                              color: AppColors.primaryNavy,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.chevron_right,
                                  color: AppColors.secondaryText,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primaryNavy.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        color: selected ? AppColors.primaryNavy : AppColors.secondaryText,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}
