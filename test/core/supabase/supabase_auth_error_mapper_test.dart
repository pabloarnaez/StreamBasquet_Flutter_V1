import 'package:flutter_test/flutter_test.dart';
import 'package:gotrue/gotrue.dart';

import 'package:stream_basquet/features/authentication/data/datasources/supabase/supabase_auth_client.dart';
import 'package:stream_basquet/features/authentication/domain/enums/auth_failure_type.dart';

void main() {
  group('SupabaseAuthErrorMapper.from', () {
    test('invalid_credentials y user_not_found => invalidCredentials', () {
      for (final code in ['invalid_credentials', 'user_not_found']) {
        expect(
          SupabaseAuthErrorMapper.from(
            AuthException('bad', statusCode: '400', code: code),
          ),
          AuthFailureType.invalidCredentials,
        );
      }
    });

    test('email_not_confirmed => emailNotVerified', () {
      expect(
        SupabaseAuthErrorMapper.from(
          const AuthApiException(
            'not confirmed',
            statusCode: '400',
            code: 'email_not_confirmed',
          ),
        ),
        AuthFailureType.emailNotVerified,
      );
    });

    test('user_disabled => userDisabled', () {
      expect(
        SupabaseAuthErrorMapper.from(
          const AuthApiException('disabled', code: 'user_disabled'),
        ),
        AuthFailureType.userDisabled,
      );
    });

    test('códigos de expiración => sessionExpired', () {
      for (final code in [
        'session_expired',
        'refresh_token_not_found',
        'refresh_token_revoked',
        'refresh_token_used',
        'new_session_expired',
        'bad_json',
      ]) {
        expect(
          SupabaseAuthErrorMapper.from(AuthException('expired', code: code)),
          AuthFailureType.sessionExpired,
        );
      }
    });

    test('otro AuthException gets => unknown', () {
      expect(
        SupabaseAuthErrorMapper.from(
          const AuthException('cualquier cosa', code: 'unexpected_code'),
        ),
        AuthFailureType.unknown,
      );
    });

    test('errores que no son AuthException => networkUnavailable', () {
      expect(
        SupabaseAuthErrorMapper.from(StateError('boom')),
        AuthFailureType.networkUnavailable,
      );
      expect(
        SupabaseAuthErrorMapper.from('texto plano'),
        AuthFailureType.networkUnavailable,
      );
    });
  });
}
