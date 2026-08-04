import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_settings.dart';
import '../../domain/enums/organization_module.dart';
import '../../domain/enums/organization_status.dart';
import '../../domain/enums/subscription_plan.dart';

/// Organizaciones de ejemplo para demos y tests multi-tenant.
const List<Organization> mockOrganizations = [
  Organization(
    id: 'org-a',
    name: 'Asociación de Básquet Capital',
    slug: 'asociacion-capital',
    legalName: 'Asociación de Básquet Capital',
    primaryColor: '#1E88E5',
    secondaryColor: '#1565C0',
    timezone: 'America/Argentina/Buenos_Aires',
    locale: 'es',
    countryCode: 'AR',
    status: OrganizationStatus.active,
    subscriptionPlan: SubscriptionPlan.standard,
  ),
  Organization(
    id: 'org-b',
    name: 'Liga Provincial del Litoral',
    slug: 'liga-litoral',
    legalName: 'Liga Provincial del Litoral',
    primaryColor: '#00897B',
    secondaryColor: '#00695C',
    timezone: 'America/Argentina/Cordoba',
    locale: 'es',
    countryCode: 'AR',
    status: OrganizationStatus.active,
    subscriptionPlan: SubscriptionPlan.pro,
  ),
  Organization(
    id: 'org-archived',
    name: 'Club Histórico (Archivado)',
    slug: 'club-historico',
    legalName: 'Club Histórico',
    primaryColor: '#757575',
    secondaryColor: '#616161',
    timezone: 'America/Argentina/Buenos_Aires',
    locale: 'es',
    countryCode: 'AR',
    status: OrganizationStatus.archived,
    subscriptionPlan: SubscriptionPlan.free,
  ),
];

/// Settings por defecto para cada organización de ejemplo.
const List<OrganizationSettings> mockOrganizationSettings = [
  OrganizationSettings(
    organizationId: 'org-a',
    displayName: 'Capital',
    shortName: 'ABC',
    modules: {
      OrganizationModule.clubs,
      OrganizationModule.players,
      OrganizationModule.matches,
      OrganizationModule.seasons,
      OrganizationModule.settings,
    },
    publicProfileEnabled: true,
    allowPublicLiveStreaming: false,
    dateFormat: 'dd/MM/yyyy',
    timeFormat: 'HH:mm',
    defaultMatchDurationMinutes: 40,
    defaultPeriodCount: 4,
  ),
  OrganizationSettings(
    organizationId: 'org-b',
    displayName: 'Litoral',
    shortName: 'LPL',
    modules: {
      OrganizationModule.clubs,
      OrganizationModule.players,
      OrganizationModule.matches,
      OrganizationModule.seasons,
      OrganizationModule.liveStreaming,
      OrganizationModule.settings,
    },
    publicProfileEnabled: true,
    allowPublicLiveStreaming: true,
    dateFormat: 'dd/MM/yyyy',
    timeFormat: 'HH:mm',
    defaultMatchDurationMinutes: 40,
    defaultPeriodCount: 4,
  ),
  OrganizationSettings(
    organizationId: 'org-archived',
    displayName: 'Histórico',
    shortName: 'CH',
    modules: {OrganizationModule.settings},
    publicProfileEnabled: false,
    allowPublicLiveStreaming: false,
    dateFormat: 'dd/MM/yyyy',
    timeFormat: 'HH:mm',
    defaultMatchDurationMinutes: 40,
    defaultPeriodCount: 4,
  ),
];
