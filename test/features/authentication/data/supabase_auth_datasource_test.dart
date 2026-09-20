import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authentication/data/datasources/supabase/remote_auth_client.dart';
import 'package:stream_basquet/features/authentication/data/datasources/supabase/supabase_auth_datasource.dart';
import 'package:stream_basquet/features/authentication/domain/enums/auth_failure_type.dart';
import 'package:stream_basquet/features/authentication/domain/exceptions/auth_exception.dart';

/// Fake del cliente remoto para probar el datasource sin red.
class FakeRemoteAuthClient implements RemoteAuthClient {
  final AuthException? failure;

  /// Si es true, signIn devuelve sesión nula (sin usuario).
  final bool emptySignIn;

  FakeRemoteAuthClient({this.failure, this.emptySignIn = false});

  final StreamController<RemoteAuthSession?> _controller =
      StreamController<RemoteAuthSession?>.broadcast();

  RemoteAuthSession buildSession({String email = 'user@example.com'}) {
    return RemoteAuthSession(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      expiresAt: DateTime(2026, 3, 1, 12),
      user: RemoteAuthUserInfo(
        id: 'user-remote-1',
        email: email,
        displayName: 'Ada Lovelace',
        avatarUrl: 'https://example.com/avatar.png',
        isEmailVerified: true,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  }

  @override
  Future<RemoteAuthSession> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (failure case final AuthException f) throw f;
    if (emptySignIn) {
      throw const AuthException(AuthFailureType.invalidCredentials);
    }
    return buildSession(email: email);
  }

  @override
  Future<RemoteAuthSession?> currentSession() async => buildSession();

  @override
  Future<RemoteAuthSession?> restoreSession() async => buildSession();

  @override
  Future<RemoteAuthSession> refreshSession() async => buildSession();

  @override
  Future<void> signOut() async {}

  @override
  Future<void> resetPasswordForEmail(String email) async {}

  @override
  Future<void> updateUser(RemoteAuthUserUpdate update) async {}

  @override
  Stream<RemoteAuthSession?> onAuthStateChange() => _controller.stream;
}

class ThrowingRemoteAuthClient extends FakeRemoteAuthClient {
  ThrowingRemoteAuthClient(this.error);

  final Object error;

  @override
  Future<RemoteAuthSession> signInWithPassword({
    required String email,
    required String password,
  }) async {
    throw error;
  }
}

/// Cliente que devuelve una identidad distinta por email (cambio de usuario).
class MultiUserRemoteAuthClient extends FakeRemoteAuthClient {
  @override
  Future<RemoteAuthSession> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final userId = 'user-${email.split('@').first}';
    return RemoteAuthSession(
      accessToken: 'access-token-$userId',
      refreshToken: 'refresh-token',
      expiresAt: DateTime(2026, 3, 1, 12),
      user: RemoteAuthUserInfo(
        id: userId,
        email: email,
        isEmailVerified: true,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  }
}

void main() {
  group('SupabaseAuthDatasource con cliente remoto realista', () {
    test('signIn construye AuthUser completo desde la sesión remota', () async {
      final datasource = SupabaseAuthDatasource(
        client: FakeRemoteAuthClient(),
        now: () => DateTime(2026, 2, 1, 12),
      );

      final session = await datasource.signIn(
        email: 'user@example.com',
        password: 'secret',
      );

      expect(session.userId, 'user-remote-1');
      expect(session.accessToken, 'access-token');
      expect(session.status.name, 'active');

      final user = await datasource.currentUser();
      expect(user?.id, 'user-remote-1');
      expect(user?.email, 'user@example.com');
      expect(user?.displayName, 'Ada Lovelace');
      expect(user?.avatarUrl, 'https://example.com/avatar.png');
      expect(user?.isEmailVerified, isTrue);
      expect(user?.isActive, isTrue);
      expect(user?.createdAt, DateTime(2026, 1, 1));
    });

    test('restoreSession restaura sesión y usuario', () async {
      final datasource = SupabaseAuthDatasource(client: FakeRemoteAuthClient());

      final session = await datasource.restoreSession();
      expect(session, isNotNull);
      expect(session?.userId, 'user-remote-1');
      expect(session?.expiresAt, DateTime(2026, 3, 1, 12));
    });

    test(
      'signIn con sesión remota nula traduce a invalidCredentials',
      () async {
        final datasource = SupabaseAuthDatasource(
          client: FakeRemoteAuthClient(emptySignIn: true),
        );

        expect(
          () => datasource.signIn(email: 'user@example.com', password: 'x'),
          throwsA(
            isA<AuthException>().having(
              (e) => e.type,
              'type',
              AuthFailureType.invalidCredentials,
            ),
          ),
        );
      },
    );

    test(
      'errores del cliente remoto se traducen sin filtrar el dominio',
      () async {
        final datasource = SupabaseAuthDatasource(
          client: ThrowingRemoteAuthClient(
            const AuthException(AuthFailureType.emailNotVerified),
          ),
        );

        expect(
          () => datasource.signIn(email: 'user@example.com', password: 'x'),
          throwsA(
            isA<AuthException>().having(
              (e) => e.type,
              'type',
              AuthFailureType.emailNotVerified,
            ),
          ),
        );
      },
    );

    test('excepciones no tipadas derivan a unknown', () async {
      final datasource = SupabaseAuthDatasource(
        client: ThrowingRemoteAuthClient(StateError('boom')),
      );

      expect(
        () => datasource.signIn(email: 'user@example.com', password: 'x'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.type,
            'type',
            AuthFailureType.unknown,
          ),
        ),
      );
    });

    test('signIn de otro usuario reemplaza la identidad previa', () async {
      final datasource = SupabaseAuthDatasource(
        client: MultiUserRemoteAuthClient(),
        now: () => DateTime(2026, 2, 1, 12),
      );

      await datasource.signIn(email: 'ada@example.com', password: 'secret');
      await datasource.signIn(email: 'grace@example.com', password: 'secret');

      final session = await datasource.currentSession();
      final user = await datasource.currentUser();
      expect(session?.userId, 'user-grace');
      expect(user?.id, 'user-grace');
      expect(user?.email, 'grace@example.com');
    });
  });
}
