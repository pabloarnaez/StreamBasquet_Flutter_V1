import '../../domain/entities/auth_user.dart';

/// Modelo de datos del usuario autenticado.
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.email,
    super.displayName,
    super.avatarUrl,
    super.isEmailVerified,
    super.isActive,
    required super.createdAt,
    super.lastSignInAt,
  });

  factory AuthUserModel.fromEntity(AuthUser user) => AuthUserModel(
    id: user.id,
    email: user.email,
    displayName: user.displayName,
    avatarUrl: user.avatarUrl,
    isEmailVerified: user.isEmailVerified,
    isActive: user.isActive,
    createdAt: user.createdAt,
    lastSignInAt: user.lastSignInAt,
  );

  factory AuthUserModel.fromJson(Map<String, dynamic> json) => AuthUserModel(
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

  @override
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
}
