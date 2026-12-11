import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/monitoring/crash_reporting.dart';
import '../features/app_update/presentation/widgets/update_gate.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../l10n/app_localizations.dart';

import 'locale_provider.dart';
import 'router.dart';
import 'theme.dart';

class LockedInApp extends ConsumerWidget {
  const LockedInApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);

    final themeMode = ref.watch(themeModeProvider);

    // Crash reports carry the pseudonymous customer id only (#131).
    ref.listen(
      authProvider.select((state) => state.customer?.id),
      (_, customerId) => CrashReporting.setUserId(customerId),
    );

    return MaterialApp.router(
      title: "Locked'in",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, child) => UpdateGate(child: child ?? const SizedBox()),
    );
  }
}
