import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/authorization/application/controllers/active_organization_controller.dart';
import 'package:stream_basquet/features/authorization/application/controllers/active_organization_state.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/organizations/presentation/providers/organization_branding_provider.dart';

void main() {
  test('branding cambia A/B/A y logout limpia el tenant anterior', () {
    final controller = ProviderContainer(
      overrides: [
        activeOrganizationControllerProvider.overrideWith(
          _BrandingTestController.new,
        ),
      ],
    );
    addTearDown(controller.dispose);
    final notifier =
        controller.read(activeOrganizationControllerProvider.notifier)
            as _BrandingTestController;

    notifier.replace(_state('a', '#112233', 'Tenant A'));
    expect(controller.read(organizationBrandingProvider).organizationId, 'a');
    expect(
      controller.read(organizationBrandingProvider).displayName,
      'Tenant A',
    );

    notifier.replace(_state('b', '#F2F2F2', 'Tenant B'));
    final tenantB = controller.read(organizationBrandingProvider);
    expect(tenantB.organizationId, 'b');
    expect(tenantB.onPrimary, Colors.black);

    notifier.replace(_state('a', '#112233', 'Tenant A'));
    expect(controller.read(organizationBrandingProvider).organizationId, 'a');
    expect(
      controller.read(organizationBrandingProvider).primary,
      const Color(0xFF112233),
    );

    notifier.replace(const ActiveOrganizationState());
    expect(controller.read(organizationBrandingProvider).isBase, isTrue);
  });

  test('loading o error durante switch usa fallback y no filtra branding', () {
    final controller = ProviderContainer(
      overrides: [
        activeOrganizationControllerProvider.overrideWith(
          _BrandingTestController.new,
        ),
      ],
    );
    addTearDown(controller.dispose);
    final notifier =
        controller.read(activeOrganizationControllerProvider.notifier)
            as _BrandingTestController;
    notifier.replace(_state('a', '#112233', 'Tenant A'));
    notifier.replace(
      _state('a', '#112233', 'Tenant A').copyWith(isLoading: true),
    );
    expect(controller.read(organizationBrandingProvider).isBase, isTrue);
    notifier.replace(const ActiveOrganizationState(error: 'switch failed'));
    expect(controller.read(organizationBrandingProvider).isBase, isTrue);
  });
}

ActiveOrganizationState _state(String id, String color, String displayName) {
  final organization = Organization(id: id, name: displayName, slug: 'org-$id');
  return ActiveOrganizationState(
    activeOrganizationId: id,
    activeOrganization: organization,
    organizations: [organization],
    activeOrganizationSettings: OrganizationSettings(
      organizationId: id,
      displayName: displayName,
      primaryColor: color,
    ),
  );
}

class _BrandingTestController extends ActiveOrganizationController {
  @override
  ActiveOrganizationState build() => const ActiveOrganizationState();

  void replace(ActiveOrganizationState value) => state = value;
}
