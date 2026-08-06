import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authentication/data/datasources/memory/memory_auth_datasource.dart';
import 'package:stream_basquet/features/authentication/domain/entities/auth_session.dart';
import 'package:stream_basquet/features/authentication/domain/entities/auth_user.dart';
import 'package:stream_basquet/features/authentication/domain/enums/auth_failure_type.dart';
import 'package:stream_basquet/features/authentication/domain/exceptions/auth_exception.dart';

void main() {
  late MemoryAuthDatasource datasource;

  AuthUser buildUser({
    String id = 'user-1',
    bool verified = true,
    bool active = true,
  }) {
    return AuthUser(
      id: id,
      email: 'user@example.com',
      isEmailVerified: verified,
      isActive: active,
      createdAt: DateTime(2026, 1, 1),
    );
  }

  setUp(() {
    datasource = MemoryAuthDatasource(
      now: () => DateTime(2026, 2, 1, 12),
      seedUsers: [MemorySeedUser(user: buildUser(), password: 'secret')],
    );
  });

  group('MemoryAuthDatasource', () {
    test('signIn con credenciales válidas crea sesión activa', () async {
      final session = await datasource.signIn(
        email: 'USER@example.com',
        password: 'secret',
      );

      expect(session.userId, 'user-1');
      expect(session.status.name, 'active');
      expect(datasource.currentUserSnapshot?.id, 'user-1');
    });

    test('signIn con email inválido lanza invalidCredentials', () async {
      expect(
        () => datasource.signIn(email: 'other@example.com', password: 'x'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.type,
            'type',
            AuthFailureType.invalidCredentials,
          ),
        ),
      );
    });

    test('signIn con contraseña incorrecta lanza invalidCredentials', () async {
      expect(
        () => datasource.signIn(email: 'user@example.com', password: 'wrong'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.type,
            'type',
            AuthFailureType.invalidCredentials,
          ),
        ),
      );
    });

    test('signIn con email no verificado lanza emailNotVerified', () async {
      final ds = MemoryAuthDatasource(
        seedUsers: [
          MemorySeedUser(user: buildUser(verified: false), password: 'secret'),
        ],
      );
      expect(
        () => ds.signIn(email: 'user@example.com', password: 'secret'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.type,
            'type',
            AuthFailureType.emailNotVerified,
          ),
        ),
      );
    });

    test('signIn con usuario deshabilitado lanza userDisabled', () async {
      final ds = MemoryAuthDatasource(
        seedUsers: [
          MemorySeedUser(user: buildUser(active: false), password: 'secret'),
        ],
      );
      expect(
        () => ds.signIn(email: 'user@example.com', password: 'secret'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.type,
            'type',
            AuthFailureType.userDisabled,
          ),
        ),
      );
    });

    test('restoreSession sin sesión previa devuelve null', () async {
      final restored = await datasource.restoreSession();
      expect(restored, isNull);
    });

    test('restoreSession devuelve la sesión vigente', () async {
      await datasource.signIn(email: 'user@example.com', password: 'secret');

      final restored = await datasource.restoreSession();

      expect(restored?.userId, 'user-1');
      expect(restored, isNotNull);
    });

    test('restoreSession con sesión expirada lanza sessionExpired', () async {
      var currentTime = DateTime(2026, 2, 1, 12);
      final ds = MemoryAuthDatasource(
        now: () => currentTime,
        seedUsers: [MemorySeedUser(user: buildUser(), password: 'secret')],
      );
      await ds.signIn(email: 'user@example.com', password: 'secret');

      currentTime = DateTime(2026, 2, 1, 15);

      expect(
        () => ds.restoreSession(),
        throwsA(
          isA<AuthException>().having(
            (e) => e.type,
            'type',
            AuthFailureType.sessionExpired,
          ),
        ),
      );
    });

    test('signOut limpia la sesión y emite null', () async {
      await datasource.signIn(email: 'user@example.com', password: 'secret');
      final emitted = <AuthSession?>[];
      final sub = datasource.watchAuthState().listen(emitted.add);

      await datasource.signOut();

      expect(emitted, isNotEmpty);
      expect(emitted.last, isNull);
      expect(await datasource.currentSession(), isNull);
      expect(datasource.currentUserSnapshot, isNull);
      await sub.cancel();
    });

    test('refreshSession renueva la sesión del usuario', () async {
      await datasource.signIn(email: 'user@example.com', password: 'secret');

      final refreshed = await datasource.refreshSession();

      expect(refreshed.userId, 'user-1');
    });

    test('requestPasswordReset con email desconocido lanza', () async {
      expect(
        () => datasource.requestPasswordReset('missing@example.com'),
        throwsA(isA<AuthException>()),
      );
    });

    test('injectFailure hace fallar la próxima operación', () async {
      datasource.injectFailure(AuthFailureType.sessionUnavailable);

      expect(
        () => datasource.signIn(email: 'user@example.com', password: 'secret'),
        throwsA(isA<AuthException>()),
      );

      final session = await datasource.signIn(
        email: 'user@example.com',
        password: 'secret',
      );
      expect(session, isNotNull);
    });
  });
}
