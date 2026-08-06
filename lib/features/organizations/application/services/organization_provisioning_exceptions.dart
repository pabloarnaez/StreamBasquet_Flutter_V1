import 'organization_provisioning_service.dart';

/// Representación de un fallo de la provisión atómica de una organización.
final class ProvisioningFailed implements Exception {
  const ProvisioningFailed({required this.step, this.cause});

  final OrganizationProvisioningStep step;
  final Object? cause;

  @override
  String toString() =>
      'ProvisioningFailed(step=$step${cause == null ? '' : ', cause: $cause'})';
}

/// El slug ya está en uso; la organización no se crea (idempotencia).
final class DuplicateOrganization implements Exception {
  const DuplicateOrganization();

  @override
  String toString() => 'DuplicateOrganization: el slug ya está en uso.';
}

/// Falló la restauración de un snapshot durante el rollback.
final class RollbackFailed implements Exception {
  const RollbackFailed(this.step, [this.cause]);

  final OrganizationProvisioningStep step;
  final Object? cause;

  @override
  String toString() =>
      'RollbackFailed(step=$step${cause == null ? '' : ', cause: $cause'})';
}
