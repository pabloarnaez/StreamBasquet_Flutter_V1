import 'package:equatable/equatable.dart';

/// Perfil editable del usuario (datos de preferencias y presentación).
class UserProfile extends Equatable {
  UserProfile({
    required this.userId,
    this.displayName,
    this.avatarUrl,
    this.preferredLocale,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  /// Identificador del usuario al que pertenece el perfil.
  final String userId;

  /// Nombre para mostrar preferido.
  final String? displayName;

  /// URL del avatar.
  final String? avatarUrl;

  /// Locale preferido (ej. `es`, `en`, `pt`).
  final String? preferredLocale;

  /// Última fecha de actualización del perfil.
  final DateTime updatedAt;

  UserProfile copyWith({
    String? userId,
    String? displayName,
    String? avatarUrl,
    String? preferredLocale,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      preferredLocale: preferredLocale ?? this.preferredLocale,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    userId: json['userId']?.toString() ?? '',
    displayName: json['displayName']?.toString(),
    avatarUrl: json['avatarUrl']?.toString(),
    preferredLocale: json['preferredLocale']?.toString(),
    updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'displayName': displayName,
    'avatarUrl': avatarUrl,
    'preferredLocale': preferredLocale,
    'updatedAt': updatedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    userId,
    displayName,
    avatarUrl,
    preferredLocale,
    updatedAt,
  ];
}
