import 'package:equatable/equatable.dart';

/// Acceso rápido filtrado por permiso, módulo y rol.
class DashboardQuickAction extends Equatable {
  const DashboardQuickAction({
    required this.id,
    required this.label,
    required this.route,
    this.iconKey,
    this.requiredPermission,
  });

  final String id;
  final String label;
  final String route;

  /// Clave estable para que la presentación resuelva el icono del DS-001.
  final String? iconKey;

  /// Permiso requerido (deny-by-default); `null` si no exige permiso.
  final String? requiredPermission;

  @override
  List<Object?> get props => [id, label, route, iconKey, requiredPermission];
}
