import '../../../audit/data/datasources/memory/memory_audit_datasource.dart';
import '../../../audit/domain/entities/audit_entry.dart';
import '../../../authorization/data/datasources/memory/memory_membership_datasource.dart';
import '../../../authorization/domain/catalog/role_catalog.dart';
import '../../../authorization/domain/entities/organization_membership.dart';
import '../../../authorization/domain/enums/membership_status.dart';
import '../../data/datasources/memory/memory_organization_datasource.dart';
import '../../data/datasources/memory/memory_organization_settings_datasource.dart';
import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_settings.dart';
import '../../domain/services/organization_validator.dart';
import '../../domain/services/slug_validator.dart';
import 'organization_provisioning_exceptions.dart';

enum OrganizationProvisioningStep {
  organization,
  settings,
  membership,
  audit,
  selection,
}

class OrganizationProvisioningResult {
  const OrganizationProvisioningResult({
    required this.organization,
    required this.settings,
    required this.membership,
  });

  final Organization organization;
  final OrganizationSettings settings;
  final OrganizationMembership membership;
}

/// Logical transaction used by the memory backend. Every collection is
/// restored from a snapshot when any provisioning step fails.
class OrganizationProvisioningService {
  OrganizationProvisioningService({
    required this.organizations,
    required this.settings,
    required this.memberships,
    required this.audit,
    this.validator = const OrganizationValidator(),
    this.slugValidator = const SlugValidator(),
    DateTime Function()? now,
    this.beforeStep,
    this.onSelectActive,
  }) : now = now ?? DateTime.now;

  final MemoryOrganizationDatasource organizations;
  final MemoryOrganizationSettingsDatasource settings;
  final MemoryMembershipDatasource memberships;
  final MemoryAuditDatasource audit;
  final OrganizationValidator validator;
  final SlugValidator slugValidator;
  final DateTime Function() now;
  final void Function(OrganizationProvisioningStep step)? beforeStep;
  final Future<void> Function(OrganizationProvisioningResult result)?
  onSelectActive;
  final Map<String, Future<OrganizationProvisioningResult>> _operations = {};

  Future<OrganizationProvisioningResult> provision({
    required Organization organization,
    required OrganizationSettings organizationSettings,
    required String actorId,
    required String idempotencyKey,
    Future<void> Function(OrganizationProvisioningResult result)?
    onSelectActive,
  }) {
    if (idempotencyKey.trim().isEmpty) {
      throw ArgumentError('idempotencyKey requerida.');
    }
    final existing = _operations[idempotencyKey];
    if (existing != null) return existing;
    late final Future<OrganizationProvisioningResult> operation;
    operation = _provision(
      organization: organization,
      organizationSettings: organizationSettings,
      actorId: actorId,
      onSelectActive: onSelectActive,
    ).catchError((Object error, StackTrace stackTrace) {
      _operations.remove(idempotencyKey);
      Error.throwWithStackTrace(error, stackTrace);
    });
    _operations[idempotencyKey] = operation;
    return operation;
  }

  Future<OrganizationProvisioningResult> _provision({
    required Organization organization,
    required OrganizationSettings organizationSettings,
    required String actorId,
    Future<void> Function(OrganizationProvisioningResult result)?
    onSelectActive,
  }) async {
    validator.validate(organization);
    if (actorId.trim().isEmpty)
      throw StateError('Usuario autenticado requerido.');
    if (organizationSettings.organizationId != organization.id) {
      throw ArgumentError('Settings pertenecen a otro tenant.');
    }
    final slug = slugValidator.validate(organization.slug);
    if (!slug.isValid) throw ArgumentError(slug.error);
    final duplicate = organizations.getBySlug(organization.slug);
    if (duplicate != null && duplicate.id != organization.id) {
      throw const DuplicateOrganization();
    }

    final organizationSnapshot = organizations.snapshot();
    final settingsSnapshot = settings.snapshot();
    final membershipSnapshot = memberships.snapshot();
    final auditSnapshot = audit.snapshot();
    var current = OrganizationProvisioningStep.organization;
    try {
      beforeStep?.call(OrganizationProvisioningStep.organization);
      organizations.save(organization);

      current = OrganizationProvisioningStep.settings;
      beforeStep?.call(OrganizationProvisioningStep.settings);
      settings.save(organization.id, organizationSettings);

      current = OrganizationProvisioningStep.membership;
      beforeStep?.call(OrganizationProvisioningStep.membership);
      final membership = OrganizationMembership(
        id: 'membership-${organization.id}-$actorId',
        userId: actorId,
        organizationId: organization.id,
        roleIds: const {SystemRoleCode.organizationAdmin},
        status: MembershipStatus.active,
        joinedAt: now(),
      );
      memberships.save(organization.id, membership);

      current = OrganizationProvisioningStep.audit;
      beforeStep?.call(OrganizationProvisioningStep.audit);
      audit.record(
        AuditEntry(
          id: 'audit-${organization.id}-created',
          organizationId: organization.id,
          userId: actorId,
          action: 'organizationCreated',
          resourceType: 'organization',
          resourceId: organization.id,
          details: {'slug': organization.slug},
          createdAt: now(),
        ),
      );
      current = OrganizationProvisioningStep.selection;
      beforeStep?.call(OrganizationProvisioningStep.selection);
      final result = OrganizationProvisioningResult(
        organization: organization,
        settings: organizationSettings,
        membership: membership,
      );
      await (onSelectActive ?? this.onSelectActive)?.call(result);
      return result;
    } on DuplicateOrganization {
      rethrow;
    } catch (error, _) {
      try {
        organizations.restore(organizationSnapshot);
        settings.restore(settingsSnapshot);
        memberships.restore(membershipSnapshot);
        audit.restore(auditSnapshot);
      } catch (rollbackError) {
        throw RollbackFailed(current, rollbackError);
      }
      throw ProvisioningFailed(step: current, cause: error);
    }
  }
}
