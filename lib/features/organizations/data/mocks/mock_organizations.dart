import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_settings.dart';
import '../../domain/enums/organization_module.dart';
import '../../domain/enums/organization_status.dart';
import '../../domain/enums/subscription_plan.dart';

const List<Organization> mockOrganizations = [
  Organization(
    id: 'org-a',
    name: 'AsociaciÃ³n de BÃ¡squet Capital',
    slug: 'asociacion-capital',
    legalName: 'AsociaciÃ³n de BÃ¡squet Capital',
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
    name: 'Club HistÃ³rico (Archivado)',
    slug: 'club-historico',
    legalName: 'Club HistÃ³rico',
    primaryColor: '#757575',
    secondaryColor: '#616161',
    timezone: 'America/Argentina/Buenos_Aires',
    locale: 'es',
    countryCode: 'AR',
    status: OrganizationStatus.archived,
    subscriptionPlan: SubscriptionPlan.free,
  ),
];

final List<OrganizationSettings> mockOrganizationSettings = [
  OrganizationSettings(
    organizationId: 'org-a',
    displayName: 'Capital',
    shortName: 'ABC',
    modules: const {
      OrganizationModule.clubs,
      OrganizationModule.teams,
      OrganizationModule.players,
      OrganizationModule.convocations,
      OrganizationModule.controlTable,
      OrganizationModule.liveFeed,
      OrganizationModule.matches,
      OrganizationModule.seasons,
      OrganizationModule.settings,
    },
    publicProfileEnabled: true,
  ),
  OrganizationSettings(
    organizationId: 'org-b',
    displayName: 'Litoral',
    shortName: 'LPL',
    modules: const {
      OrganizationModule.clubs,
      OrganizationModule.teams,
      OrganizationModule.players,
      OrganizationModule.convocations,
      OrganizationModule.controlTable,
      OrganizationModule.liveFeed,
      OrganizationModule.matches,
      OrganizationModule.seasons,
      OrganizationModule.liveStreaming,
      OrganizationModule.settings,
    },
    publicProfileEnabled: true,
    allowPublicLiveStreaming: true,
  ),
  OrganizationSettings(
    organizationId: 'org-archived',
    displayName: 'HistÃ³rico',
    shortName: 'CH',
    modules: const {OrganizationModule.settings},
  ),
];
