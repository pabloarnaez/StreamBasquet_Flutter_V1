import '../../domain/entities/auth_session.dart';
import '../../domain/enums/session_status.dart';

/// Modelo de datos de la sesión de autenticación.
class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.id,
    required super.userId,
    required super.accessToken,
    super.refreshToken,
    super.status,
    required super.expiresAt,
    required super.createdAt,
  });

  factory AuthSessionModel.fromEntity(AuthSession session) => AuthSessionModel(
    id: session.id,
    userId: session.userId,
    accessToken: session.accessToken,
    refreshToken: session.refreshToken,
    status: session.status,
    expiresAt: session.expiresAt,
    createdAt: session.createdAt,
  );

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) =>
      AuthSessionModel(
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

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'status': status.name,
    'expiresAt': expiresAt.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  static SessionStatus _sessionStatus(String? value) => SessionStatus.values
      .firstWhere((s) => s.name == value, orElse: () => SessionStatus.active);
}
