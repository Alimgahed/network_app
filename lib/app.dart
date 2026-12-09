import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/routes/app_router.dart';
import 'package:network_app/core/theme/app_theme.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Root application widget.
class NetworkMonitorApp extends ConsumerWidget {
  const NetworkMonitorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    final locale = settingsAsync.maybeWhen(
      data: (s) => s.locale,
      orElse: () => const Locale('en'),
    );

    return MaterialApp.router(
      title: 'Network Monitor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: AppRouter.router,
      builder: (context, child) {
        return Directionality(
          textDirection: locale.languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
