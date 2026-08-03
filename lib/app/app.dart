import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/app_localizations.dart';
import '../core/providers/core_providers.dart';
import '../core/router/app_router.dart';
import '../core/router/router_container.dart';
import '../core/theme/app_theme.dart';
import '../features/authentication/application/controllers/auth_controller.dart';
import '../features/authorization/application/providers/authorization_providers.dart';

/// The root widget of Stream Básquet.
///
/// Configures Material 3 theming, GoRouter navigation, and multi-language
/// localization support. Must be wrapped in a [ProviderScope] at the
/// application entry point.
class StreamBasquetApp extends ConsumerWidget {
  const StreamBasquetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);

    ref.listen(authControllerProvider, (previous, next) {
      routerRefresh.refresh();
    });
    ref.listen(activeOrganizationControllerProvider, (previous, next) {
      routerRefresh.refresh();
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppLocalizations(locale).appTitle,
      routerConfig: appRouter,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('es'), Locale('pt')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
