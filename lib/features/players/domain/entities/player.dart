import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';
import 'dominant_hand.dart';
import 'person.dart';
import 'player_position.dart';
import 'player_status.dart';

class Player extends Equatable {
  Player({
    required this.id,
    required String organizationId,
    required this.person,
    this.number,
    this.position,
    this.height,
    this.weight,
    this.dominantHand,
    this.sportsLicense,
    this.medicalClearance,
    this.status = PlayerStatus.activo,
    this.teamId,
  }) : organizationId = requireOrganizationId(organizationId) {
    if (id.trim().isEmpty) throw ArgumentError.value(id, 'id');
    if (person.organizationId != organizationId) throw const TenantMismatch();
  }

  final String id;
  final Person person;
  final int? number;
  final PlayerPosition? position;
  final double? height;
  final double? weight;
  final DominantHand? dominantHand;
  final String? sportsLicense;
  final DateTime? medicalClearance;
  final PlayerStatus status;

  /// TRANSITIONAL: Se mantiene temporalmente para compatibilidad.
  ///
  /// La fuente de verdad para la pertenencia de un jugador a un equipo
  /// es ahora [RosterMembership] (lib/features/tournaments/).
  /// Este campo se eliminará cuando toda la UI migre a RosterMembership.
  final String? teamId;

  /// Organización (tenant) a la que pertenece el jugador.
  final String organizationId;

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id']?.toString() ?? '',
      person: Person.fromJson(
        json['person'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
      number:
          json['number'] != null
              ? int.tryParse(json['number'].toString())
              : null,
      position: PlayerPosition.fromString(json['position']?.toString()),
      height:
          json['height'] != null
              ? double.tryParse(json['height'].toString())
              : null,
      weight:
          json['weight'] != null
              ? double.tryParse(json['weight'].toString())
              : null,
      dominantHand: DominantHand.fromString(json['dominantHand']?.toString()),
      sportsLicense: json['sportsLicense']?.toString(),
      medicalClearance:
          json['medicalClearance'] != null
              ? DateTime.tryParse(json['medicalClearance'].toString())
              : null,
      status: PlayerStatus.fromString(json['status']?.toString()),
      teamId: json['teamId']?.toString(),
      organizationId: organizationIdFromJson(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'person': person.toJson(),
      'number': number,
      'position': position?.name,
      'height': height,
      'weight': weight,
      'dominantHand': dominantHand?.name,
      'sportsLicense': sportsLicense,
      'medicalClearance': medicalClearance?.toIso8601String(),
      'status': status.name,
      'teamId': teamId,
      'organizationId': organizationId,
    };
  }

  Player copyWith({
    String? id,
    Person? person,
    int? number,
    PlayerPosition? position,
    double? height,
    double? weight,
    DominantHand? dominantHand,
    String? sportsLicense,
    DateTime? medicalClearance,
    PlayerStatus? status,
    String? teamId,
  }) {
    return Player(
      id: id ?? this.id,
      person: person ?? this.person,
      number: number ?? this.number,
      position: position ?? this.position,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      dominantHand: dominantHand ?? this.dominantHand,
      sportsLicense: sportsLicense ?? this.sportsLicense,
      medicalClearance: medicalClearance ?? this.medicalClearance,
      status: status ?? this.status,
      teamId: teamId ?? this.teamId,
      organizationId: organizationId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    person,
    number,
    position,
    height,
    weight,
    dominantHand,
    sportsLicense,
    medicalClearance,
    status,
    teamId,
    organizationId,
  ];
}
