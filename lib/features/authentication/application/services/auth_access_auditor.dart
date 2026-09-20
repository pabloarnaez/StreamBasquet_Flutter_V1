import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../audit/data/repositories/supabase/supabase_audit_repository.dart';
import '../../../audit/domain/entities/audit_entry.dart';
import '../../../audit/domain/repositories/audit_repository.dart';

/// Acciones de auditoría relacionadas con autenticación.
class AuthAuditAction {
  AuthAuditAction._();

  static const String signInSuccess = 'auth.sign_in_success';
  static const String signInFailed = 'auth.sign_in_failed';
  static const String signOut = 'auth.sign_out';
  static const String sessionRestored = 'auth.session_restored';
  static const String sessionExpired = 'auth.session_expired';
  static const String accessDenied = 'auth.access_denied';
}

/// Registra eventos de acceso en el repositorio de auditoría.
class AuthAccessAuditor {
  AuthAccessAuditor(this._auditRepository);

  final AuditRepository _auditRepository;

  Future<void> recordSignInSuccess({
    required String userId,
    String? organizationId,
  }) {
    return _record(
      action: AuthAuditAction.signInSuccess,
      userId: userId,
      organizationId: organizationId ?? '',
      resourceId: userId,
      details: const {'method': 'password'},
    );
  }

  Future<void> recordSignInFailed({
    String? userId,
    String? organizationId,
    required String reason,
  }) {
    return _record(
      action: AuthAuditAction.signInFailed,
      userId: userId ?? '',
      organizationId: organizationId ?? '',
      details: {'reason': reason},
    );
  }

  Future<void> recordSignOut({required String userId, String? organizationId}) {
    return _record(
      action: AuthAuditAction.signOut,
      userId: userId,
      organizationId: organizationId ?? '',
      resourceId: userId,
    );
  }

  Future<void> recordSessionRestored({
    required String userId,
    String? organizationId,
  }) {
    return _record(
      action: AuthAuditAction.sessionRestored,
      userId: userId,
      organizationId: organizationId ?? '',
      resourceId: userId,
    );
  }

  Future<void> recordAccessDenied({
    required String userId,
    required String resource,
    String? organizationId,
  }) {
    return _record(
      action: AuthAuditAction.accessDenied,
      userId: userId,
      organizationId: organizationId ?? '',
      resourceType: 'route',
      resourceId: resource,
    );
  }

  Future<void> _record({
    required String action,
    required String userId,
    required String organizationId,
    String resourceType = 'auth',
    String? resourceId,
    Map<String, dynamic> details = const {},
  }) {
    // La auditoría no puede romper el flujo de autenticación: los eventos
    // previos a la resolución del tenant no tienen organización asignable.
    if (organizationId.trim().isEmpty || userId.trim().isEmpty) {
      return Future.value();
    }
    try {
      final entry = AuditEntry(
        id: 'audit-$action-${DateTime.now().microsecondsSinceEpoch}',
        organizationId: organizationId,
        userId: userId,
        action: action,
        resourceType: resourceType,
        resourceId: resourceId,
        details: details,
      );
      return _auditRepository.record(entry);
    } catch (_) {
      return Future.value();
    }
  }
}

final authAccessAuditorProvider = Provider<AuthAccessAuditor>((ref) {
  return AuthAccessAuditor(ref.watch(auditRepositoryProvider));
});
