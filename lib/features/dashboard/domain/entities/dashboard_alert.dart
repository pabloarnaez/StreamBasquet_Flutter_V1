import 'package:equatable/equatable.dart';

/// Severidad de una alerta derivada.
enum DashboardAlertSeverity { info, warning, critical }

/// Tipo de alerta derivada de los datos agregados.
enum DashboardAlertType {
  missingConvocations,
  controlTableNotReady,
  pendingSync,
  syncConflict,
  incompleteData,
}

/// Alerta derivada automáticamente del estado del tenant.
class DashboardAlert extends Equatable {
  const DashboardAlert({
    required this.type,
    required this.severity,
    required this.title,
    this.message,
  });

  final DashboardAlertType type;
  final DashboardAlertSeverity severity;
  final String title;
  final String? message;

  @override
  List<Object?> get props => [type, severity, title, message];
}
