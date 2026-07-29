import 'package:equatable/equatable.dart';

/// Entidad de suscripción del usuario.
class Subscription extends Equatable {
  /// Crea una entidad de suscripción inmutable.
  const Subscription({
    required this.id,
    required this.name,
    this.status,
    this.expiresAt,
  });

  /// Identificador único.
  final String id;

  /// Nombre de la suscripción.
  final String name;

  /// Estado de la suscripción.
  final String? status;

  /// Fecha de expiración.
  final DateTime? expiresAt;

  /// Convierte un mapa JSON a una entidad [Subscription].
  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      status: json['status']?.toString(),
      expiresAt:
          json['expiresAt'] != null
              ? DateTime.tryParse(json['expiresAt'].toString())
              : null,
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, name, status, expiresAt];
}
