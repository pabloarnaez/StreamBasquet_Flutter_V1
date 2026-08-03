import 'package:equatable/equatable.dart';

/// Entidad de usuario autenticado.
///
/// Representa la identidad del usuario a nivel de autenticación, con datos
/// gestionados por el servicio de autenticación (email, verificación, estado).
/// No confundir con el perfil de usuario ([UserProfile]) ni con el `Player`
/// del dominio deportivo.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.email,
    this.displayName,
    this.avatarUrl,
    this.isEmailVerified = false,
    this.isActive = true,
    required this.createdAt,
    this.lastSignInAt,
  });

  /// Identificador único del usuario.
  final String id;

  /// Email del usuario.
  final String email;

  /// Nombre para mostrar.
  final String? displayName;

  /// URL del avatar.
  final String? avatarUrl;

  /// Indica si el email fue verificado.
  final bool isEmailVerified;

  /// Indica si la cuenta está activa.
  final bool isActive;

  /// Fecha de creación de la cuenta.
  final DateTime createdAt;

  /// Último inicio de sesión registrado.
  final DateTime? lastSignInAt;

  AuthUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? avatarUrl,
    bool? isEmailVerified,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastSignInAt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastSignInAt: lastSignInAt ?? this.lastSignInAt,
    );
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    displayName: json['displayName']?.toString(),
    avatarUrl: json['avatarUrl']?.toString(),
    isEmailVerified: json['isEmailVerified'] == true,
    isActive: json['isActive'] != false,
    createdAt:
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now(),
    lastSignInAt: DateTime.tryParse(json['lastSignInAt']?.toString() ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'avatarUrl': avatarUrl,
    'isEmailVerified': isEmailVerified,
    'isActive': isActive,
    'createdAt': createdAt.toIso8601String(),
    'lastSignInAt': lastSignInAt?.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    email,
    displayName,
    avatarUrl,
    isEmailVerified,
    isActive,
    createdAt,
    lastSignInAt,
  ];
}
