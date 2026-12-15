import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/borrowers/borrower_directory_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/loans/loan_details_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../shared/widgets/status_badge.dart';
import '../data/lend_ledger_state.dart';
import '../theme/app_colors.dart';
import '../theme/text_scale_provider.dart';
import '../utils/currency_formatter.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onNavigateToPeople: () => setState(() => _currentIndex = 1),
      ),
      const BorrowerDirectoryScreen(),
      const _LoansTabScreen(),
      const ReportsScreen(),
      const _UserProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'People',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Loans',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _LoansTabScreen extends StatefulWidget {
  const _LoansTabScreen();

  @override
  State<_LoansTabScreen> createState() => _LoansTabScreenState();
}

class _LoansTabScreenState extends State<_LoansTabScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loans = context.watch<LendLedgerState>().loans.where((l) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return l.loanId.toLowerCase().contains(q) ||
          l.borrowerName.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Loans')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Search by loan ID or borrower...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: loans.isEmpty
                ? const Center(child: Text('No loans found'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: loans.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final loan = loans[index];
                      return Card(
                        child: ListTile(
                          title: Text(
                            'Loan #${loan.loanId} • ${loan.borrowerName}',
                          ),
                          subtitle: Text(
                            'Outstanding: ${CurrencyFormatter.format(loan.outstandingPrincipal)}',
                          ),
                          trailing: StatusBadge.fromLoanStatus(loan.status),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LoanDetailsScreen(loan: loan),
                              ),
                            );
                          },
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

class _UserProfileScreen extends StatelessWidget {
  const _UserProfileScreen();

  @override
  Widget build(BuildContext context) {
    final textScaleProvider = context.watch<TextScaleProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                radius: 26,
                backgroundColor:
                    AppColors.primaryNavy.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primaryNavy,
                  size: 28,
                ),
              ),
              title: Text(
                'Lender Account',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text('Local SQLite + Excel Sync Active'),
            ),
          ),
          const SizedBox(height: 20),
          Text('Text Size Preference', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Choose a comfortable reading size. System font scaling is also respected.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: AppTextSize.values.map((size) {
                return RadioListTile<AppTextSize>(
                  title: Text(size.label, style: textTheme.bodyLarge),
                  value: size,
                  groupValue: textScaleProvider.textSize,
                  activeColor: AppColors.primaryNavy,
                  onChanged: (value) {
                    if (value != null) {
                      textScaleProvider.setTextSize(value);
                    }
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
