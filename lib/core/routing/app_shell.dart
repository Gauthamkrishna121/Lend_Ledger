import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/borrowers/borrower_directory_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../theme/app_colors.dart';
import '../theme/text_scale_provider.dart';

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
      const _PlaceholderScreen(
        title: 'Loans',
        message: 'Loan creation & ledger details will be built in Phase 3.',
        icon: Icons.receipt_long_outlined,
      ),
      const _PlaceholderScreen(
        title: 'Reports',
        message: 'Financial reports & CSV/PDF export will be built in Phase 7.',
        icon: Icons.bar_chart_outlined,
      ),
      const _SettingsPreviewScreen(),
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
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: AppColors.secondaryText),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.secondaryText,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsPreviewScreen extends StatelessWidget {
  const _SettingsPreviewScreen();

  @override
  Widget build(BuildContext context) {
    final textScaleProvider = context.watch<TextScaleProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
