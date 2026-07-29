import 'package:equatable/equatable.dart';

/// Entidad de notificación del usuario.
class Notification extends Equatable {
  /// Crea una entidad de notificación inmutable.
  const Notification({
    required this.id,
    required this.title,
    required this.message,
    this.isRead = false,
    this.createdAt,
  });

  /// Identificador único.
  final String id;

  /// Título de la notificación.
  final String title;

  /// Cuerpo del mensaje.
  final String message;

  /// Indica si la notificación ya fue leída.
  final bool isRead;

  /// Fecha de creación.
  final DateTime? createdAt;

  /// Convierte un mapa JSON a una entidad [Notification].
  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      isRead: json['isRead'] == true,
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
      'title': title,
      'message': message,
      'isRead': isRead,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, title, message, isRead, createdAt];
}
