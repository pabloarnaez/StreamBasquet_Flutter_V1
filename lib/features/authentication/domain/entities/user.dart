import 'package:equatable/equatable.dart';

/// Entidad de usuario del dominio.
class User extends Equatable {
  /// Crea una entidad de usuario inmutable.
  const User({
    required this.id,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.roleId,
    this.createdAt,
  });

  /// Identificador único del usuario.
  final String id;

  /// Correo electrónico del usuario.
  final String? email;

  /// Nombre visible del usuario.
  final String? displayName;

  /// URL del avatar del usuario.
  final String? avatarUrl;

  /// Identificador del rol asociado.
  final String? roleId;

  /// Fecha de creación del registro.
  final DateTime? createdAt;

  /// Convierte un mapa JSON a una entidad [User].
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString(),
      displayName: json['displayName']?.toString(),
      avatarUrl: json['avatarUrl']?.toString(),
      roleId: json['roleId']?.toString(),
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString())
              : null,
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'roleId': roleId,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    email,
    displayName,
    avatarUrl,
    roleId,
    createdAt,
  ];
}
