import 'package:equatable/equatable.dart';

import '../enums/session_status.dart';

/// Sesión de autenticación vigente del usuario.
class AuthSession extends Equatable {
  const AuthSession({
    required this.id,
    required this.userId,
    required this.accessToken,
    this.refreshToken,
    this.status = SessionStatus.active,
    required this.expiresAt,
    required this.createdAt,
  });

  /// Identificador de la sesión.
  final String id;

  /// Identificador del usuario dueño de la sesión.
  final String userId;

  /// Token de acceso.
  final String accessToken;

  /// Token de refresco, si está disponible.
  final String? refreshToken;

  /// Estado de la sesión.
  final SessionStatus status;

  /// Momento de expiración del acceso.
  final DateTime expiresAt;

  /// Momento de creación de la sesión.
  final DateTime createdAt;

  AuthSession copyWith({
    String? id,
    String? userId,
    String? accessToken,
    String? refreshToken,
    SessionStatus? status,
    DateTime? expiresAt,
    DateTime? createdAt,
  }) {
    return AuthSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Indica si el acceso ya expiró según [now].
  bool isExpiredAt(DateTime now) => expiresAt.isBefore(now);

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    id: json['id']?.toString() ?? '',
    userId: json['userId']?.toString() ?? '',
    accessToken: json['accessToken']?.toString() ?? '',
    refreshToken: json['refreshToken']?.toString(),
    status: _sessionStatus(json['status']?.toString()),
    expiresAt:
        DateTime.tryParse(json['expiresAt']?.toString() ?? '') ??
        DateTime.now(),
    createdAt:
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now(),
  );

  static SessionStatus _sessionStatus(String? value) => SessionStatus.values
      .firstWhere((s) => s.name == value, orElse: () => SessionStatus.active);

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'status': status.name,
    'expiresAt': expiresAt.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    userId,
    accessToken,
    refreshToken,
    status,
    expiresAt,
    createdAt,
  ];
}
