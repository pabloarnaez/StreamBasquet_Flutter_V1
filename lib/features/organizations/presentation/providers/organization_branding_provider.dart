import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../authorization/application/providers/authorization_providers.dart';

class OrganizationBranding {
  const OrganizationBranding({
    required this.organizationId,
    required this.displayName,
    required this.primary,
    required this.secondary,
    required this.onPrimary,
    this.logoUrl,
  });

  final String? organizationId;
  final String displayName;
  final String? logoUrl;
  final Color primary;
  final Color secondary;
  final Color onPrimary;

  bool get isBase => organizationId == null;
}

class OrganizationBrandingResolver {
  const OrganizationBrandingResolver();

  static const Color fallbackPrimary = Color(0xFF1565C0);
  static const Color fallbackSecondary = Color(0xFFFF8F00);

  Color parseColor(String? value, Color fallback) {
    if (value == null || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value)) {
      return fallback;
    }
    return Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
  }

  Color contrastingText(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
          ? Colors.white
          : Colors.black;
}

final organizationBrandingProvider = Provider<OrganizationBranding>((ref) {
  final state = ref.watch(activeOrganizationControllerProvider);
  final organization = state.activeOrganization;
  final settings = state.activeOrganizationSettings;
  const resolver = OrganizationBrandingResolver();
  if (organization == null || settings == null || state.isLoading) {
    return const OrganizationBranding(
      organizationId: null,
      displayName: 'Stream BÃ¡squet',
      primary: OrganizationBrandingResolver.fallbackPrimary,
      secondary: OrganizationBrandingResolver.fallbackSecondary,
      onPrimary: Colors.white,
    );
  }
  final primary = resolver.parseColor(
    settings.primaryColor,
    OrganizationBrandingResolver.fallbackPrimary,
  );
  return OrganizationBranding(
    organizationId: organization.id,
    displayName: settings.displayName ?? organization.name,
    logoUrl: settings.logoUrl ?? organization.logoUrl,
    primary: primary,
    secondary: resolver.parseColor(
      settings.secondaryColor,
      OrganizationBrandingResolver.fallbackSecondary,
    ),
    onPrimary: resolver.contrastingText(primary),
  );
});

final tenantLightThemeProvider = Provider<ThemeData>((ref) {
  final branding = ref.watch(organizationBrandingProvider);
  if (branding.isBase) return AppTheme.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: branding.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: branding.primary,
    onPrimary: branding.onPrimary,
    secondary: branding.secondary,
  );
  return AppTheme.light.copyWith(colorScheme: scheme);
});

final tenantDarkThemeProvider = Provider<ThemeData>((ref) {
  final branding = ref.watch(organizationBrandingProvider);
  if (branding.isBase) return AppTheme.dark;
  return AppTheme.dark.copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: branding.primary,
      brightness: Brightness.dark,
    ).copyWith(primary: branding.primary, secondary: branding.secondary),
  );
});
