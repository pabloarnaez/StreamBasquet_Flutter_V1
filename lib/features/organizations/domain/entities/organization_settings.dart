import 'package:equatable/equatable.dart';

import '../enums/organization_module.dart';

/// Configuración operativa de una organización (una por tenant).
class OrganizationSettings extends Equatable {
  const OrganizationSettings({
    required this.organizationId,
    this.displayName,
    this.shortName,
    this.logoUrl,
    this.faviconUrl,
    this.primaryColor = '#1565C0',
    this.secondaryColor = '#FF8F00',
    this.timezone = 'America/Argentina/Buenos_Aires',
    this.locale = 'es',
    this.modules = const {
      OrganizationModule.clubs,
      OrganizationModule.players,
      OrganizationModule.matches,
      OrganizationModule.seasons,
      OrganizationModule.settings,
    },
    this.publicProfileEnabled = false,
    this.allowPublicLiveStreaming = false,
    this.dateFormat = 'dd/MM/yyyy',
    this.timeFormat = 'HH:mm',
    this.defaultMatchDurationMinutes = 40,
    this.defaultPeriodCount = 4,
    this.createdAt,
    this.updatedAt,
  });

  /// Organización a la que pertenece esta configuración.
  final String organizationId;

  /// Nombre de visualización alternativo.
  final String? displayName;

  /// Nombre corto.
  final String? shortName;
  final String? logoUrl;
  final String? faviconUrl;
  final String primaryColor;
  final String secondaryColor;
  final String timezone;
  final String locale;

  /// Módulos habilitados.
  final Set<OrganizationModule> modules;

  /// Permite un perfil público de la organización.
  final bool publicProfileEnabled;

  /// Permite transmisiones públicas.
  final bool allowPublicLiveStreaming;

  /// Formato de fecha.
  final String dateFormat;

  /// Formato de hora.
  final String timeFormat;

  /// Duración por defecto de un partido (minutos).
  final int defaultMatchDurationMinutes;

  /// Cantidad de períodos por defecto.
  final int defaultPeriodCount;
  final DateTime? createdAt;

  final DateTime? updatedAt;

  bool isModuleEnabled(OrganizationModule module) => modules.contains(module);

  factory OrganizationSettings.fromJson(Map<String, dynamic> json) {
    final rawModules = json['modules'];
    final modules = <OrganizationModule>{
      if (rawModules is List)
        for (final code in rawModules)
          if (OrganizationModule.values.any((m) => m.code == code))
            OrganizationModule.values.firstWhere((m) => m.code == code),
    };
    return OrganizationSettings(
      organizationId: json['organizationId']?.toString() ?? '',
      displayName: json['displayName']?.toString(),
      shortName: json['shortName']?.toString(),
      logoUrl: json['logoUrl']?.toString(),
      faviconUrl: json['faviconUrl']?.toString(),
      primaryColor: json['primaryColor']?.toString() ?? '#1565C0',
      secondaryColor: json['secondaryColor']?.toString() ?? '#FF8F00',
      timezone:
          json['timezone']?.toString() ?? 'America/Argentina/Buenos_Aires',
      locale: json['locale']?.toString() ?? 'es',
      modules: modules,
      publicProfileEnabled: json['publicProfileEnabled'] == true,
      allowPublicLiveStreaming: json['allowPublicLiveStreaming'] == true,
      dateFormat: json['dateFormat']?.toString() ?? 'dd/MM/yyyy',
      timeFormat: json['timeFormat']?.toString() ?? 'HH:mm',
      defaultMatchDurationMinutes:
          json['defaultMatchDurationMinutes'] is int
              ? json['defaultMatchDurationMinutes'] as int
              : 40,
      defaultPeriodCount:
          json['defaultPeriodCount'] is int
              ? json['defaultPeriodCount'] as int
              : 4,
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'organizationId': organizationId,
      'displayName': displayName,
      'shortName': shortName,
      'logoUrl': logoUrl,
      'faviconUrl': faviconUrl,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'timezone': timezone,
      'locale': locale,
      'modules': modules.map((m) => m.code).toList(),
      'publicProfileEnabled': publicProfileEnabled,
      'allowPublicLiveStreaming': allowPublicLiveStreaming,
      'dateFormat': dateFormat,
      'timeFormat': timeFormat,
      'defaultMatchDurationMinutes': defaultMatchDurationMinutes,
      'defaultPeriodCount': defaultPeriodCount,
      'updatedAt': updatedAt?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  OrganizationSettings copyWith({
    String? displayName,
    String? shortName,
    String? logoUrl,
    String? faviconUrl,
    String? primaryColor,
    String? secondaryColor,
    String? timezone,
    String? locale,
    Set<OrganizationModule>? modules,
    bool? publicProfileEnabled,
    bool? allowPublicLiveStreaming,
    String? dateFormat,
    String? timeFormat,
    int? defaultMatchDurationMinutes,
    int? defaultPeriodCount,
    DateTime? updatedAt,
    DateTime? createdAt,
  }) {
    return OrganizationSettings(
      organizationId: organizationId,
      displayName: displayName ?? this.displayName,
      shortName: shortName ?? this.shortName,
      logoUrl: logoUrl ?? this.logoUrl,
      faviconUrl: faviconUrl ?? this.faviconUrl,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      timezone: timezone ?? this.timezone,
      locale: locale ?? this.locale,
      modules: modules ?? this.modules,
      publicProfileEnabled: publicProfileEnabled ?? this.publicProfileEnabled,
      allowPublicLiveStreaming:
          allowPublicLiveStreaming ?? this.allowPublicLiveStreaming,
      dateFormat: dateFormat ?? this.dateFormat,
      timeFormat: timeFormat ?? this.timeFormat,
      defaultMatchDurationMinutes:
          defaultMatchDurationMinutes ?? this.defaultMatchDurationMinutes,
      defaultPeriodCount: defaultPeriodCount ?? this.defaultPeriodCount,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    organizationId,
    displayName,
    shortName,
    logoUrl,
    faviconUrl,
    primaryColor,
    secondaryColor,
    timezone,
    locale,
    modules,
    publicProfileEnabled,
    allowPublicLiveStreaming,
    dateFormat,
    timeFormat,
    defaultMatchDurationMinutes,
    defaultPeriodCount,
    updatedAt,
    createdAt,
  ];
}
