import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/app_localizations.dart';
import '../core/providers/core_providers.dart';
import '../core/router/app_router.dart';
import '../core/router/router_container.dart';
import '../features/authentication/application/controllers/auth_controller.dart';
import '../features/authentication/domain/enums/auth_status.dart';
import '../features/authorization/application/providers/authorization_providers.dart';
import '../features/organizations/presentation/providers/organization_branding_provider.dart';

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
    final lightTheme = ref.watch(tenantLightThemeProvider);
    final darkTheme = ref.watch(tenantDarkThemeProvider);
    final branding = ref.watch(organizationBrandingProvider);

    ref.listen(authControllerProvider, (previous, next) {
      final previousUserId = previous?.user?.id;
      final userId = next.user?.id;
      final userChanged =
          previousUserId != null && userId != null && previousUserId != userId;
      if (next.status == AuthStatus.unauthenticated ||
          next.status == AuthStatus.error ||
          userChanged) {
        final notifier = ref.read(
          activeOrganizationControllerProvider.notifier,
        );
        notifier.clear();
      }
      routerRefresh.refresh();
    });
    ref.listen(activeOrganizationControllerProvider, (previous, next) {
      routerRefresh.refresh();
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title:
          branding.isBase
              ? AppLocalizations(locale).appTitle
              : branding.displayName,
      routerConfig: appRouter,
      theme: lightTheme,
      darkTheme: darkTheme,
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
