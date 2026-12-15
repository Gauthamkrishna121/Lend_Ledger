import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/data/lend_ledger_state.dart';
import 'features/auth/welcome_screen.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/text_scale_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TextScaleProvider()),
        ChangeNotifierProvider(create: (_) => LendLedgerState()),
      ],
      child: const LendLedgerApp(),
    ),
  );
}

class LendLedgerApp extends StatelessWidget {
  const LendLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textScale = context.watch<TextScaleProvider>().scaleFactor;

    return MaterialApp(
      title: 'LendLedger',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final systemScale = mediaQuery.textScaler.scale(1.0);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(systemScale * textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const WelcomeScreen(),
    );
  }
}
