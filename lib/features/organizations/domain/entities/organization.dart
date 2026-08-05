import 'package:equatable/equatable.dart';

import '../enums/organization_status.dart';
import '../enums/subscription_plan.dart';

/// Entidad del dominio que representa una organización (tenant).
class Organization extends Equatable {
  const Organization({
    required this.id,
    required this.name,
    required this.slug,
    this.legalName,
    this.description,
    this.logoUrl,
    this.primaryColor,
    this.secondaryColor,
    this.timezone = 'America/Argentina/Buenos_Aires',
    this.locale = 'es',
    this.countryCode = 'AR',
    this.status = OrganizationStatus.active,
    this.subscriptionPlan = SubscriptionPlan.free,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  }) : assert(id != ''),
       assert(name != ''),
       assert(timezone != ''),
       assert(locale != ''),
       assert(countryCode.length == 2),
       assert(primaryColor == null || primaryColor.length == 7),
       assert(secondaryColor == null || secondaryColor.length == 7);

  /// Identificador único de la organización.
  final String id;

  /// Nombre público de la organización.
  final String name;

  /// Slug único y canónico usado en URLs.
  final String slug;

  /// Razón social (opcional).
  final String? legalName;
  final String? description;

  /// URL del logo.
  final String? logoUrl;

  /// Color primario de la marca (formato hex `#RRGGBB`).
  final String? primaryColor;

  /// Color secundario de la marca.
  final String? secondaryColor;

  /// Zona horaria de la organización (IANA).
  final String timezone;

  /// Locale por defecto.
  final String locale;

  /// Código de país ISO 3166-1 alpha-2.
  final String countryCode;

  /// Estado del ciclo de vida.
  final OrganizationStatus status;

  /// Plan de suscripción.
  final SubscriptionPlan subscriptionPlan;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  bool get isActive => status == OrganizationStatus.active;

  bool get isArchived => status == OrganizationStatus.archived;

  factory Organization.fromJson(Map<String, dynamic> json) {
    return Organization(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      legalName: json['legalName']?.toString(),
      description: json['description']?.toString(),
      logoUrl: json['logoUrl']?.toString(),
      primaryColor: json['primaryColor']?.toString(),
      secondaryColor: json['secondaryColor']?.toString(),
      timezone:
          json['timezone']?.toString() ?? 'America/Argentina/Buenos_Aires',
      locale: json['locale']?.toString() ?? 'es',
      countryCode: json['countryCode']?.toString() ?? 'AR',
      status: OrganizationStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => OrganizationStatus.active,
      ),
      subscriptionPlan: SubscriptionPlan.values.firstWhere(
        (p) => p.name == json['subscriptionPlan'],
        orElse: () => SubscriptionPlan.free,
      ),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
      deletedAt: DateTime.tryParse(json['deletedAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'legalName': legalName,
      'description': description,
      'logoUrl': logoUrl,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'timezone': timezone,
      'locale': locale,
      'countryCode': countryCode,
      'status': status.name,
      'subscriptionPlan': subscriptionPlan.name,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }

  Organization copyWith({
    String? name,
    String? slug,
    String? legalName,
    String? description,
    String? logoUrl,
    String? primaryColor,
    String? secondaryColor,
    String? timezone,
    String? locale,
    String? countryCode,
    OrganizationStatus? status,
    SubscriptionPlan? subscriptionPlan,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Organization(
      id: id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      legalName: legalName ?? this.legalName,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      timezone: timezone ?? this.timezone,
      locale: locale ?? this.locale,
      countryCode: countryCode ?? this.countryCode,
      status: status ?? this.status,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    legalName,
    description,
    logoUrl,
    primaryColor,
    secondaryColor,
    timezone,
    locale,
    countryCode,
    status,
    subscriptionPlan,
    createdAt,
    updatedAt,
    deletedAt,
  ];
}
