import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/core/router/auth_redirect.dart';
import 'package:stream_basquet/core/router/app_routes.dart';
import 'package:stream_basquet/features/authentication/application/controllers/auth_state.dart';
import 'package:stream_basquet/features/authentication/domain/enums/auth_status.dart';
import 'package:stream_basquet/features/authorization/application/controllers/active_organization_state.dart';

void main() {
  const authenticated = AuthState(status: AuthStatus.authenticated);
  const unauthenticated = AuthState(status: AuthStatus.unauthenticated);
  const orgState = ActiveOrganizationState();

  group('resolveAuthRedirect con backend no disponible', () {
    test('solo la página de configuración queda accesible', () {
      expect(
        resolveAuthRedirect(
          authState: unauthenticated,
          orgState: orgState,
          path: AppRoutes.login,
          backendAvailable: false,
        ),
        AppRoutes.configurationError,
      );
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: orgState,
          path: AppRoutes.dashboard,
          backendAvailable: false,
        ),
        AppRoutes.configurationError,
      );
    });

    test('la página de configuración nunca redirige', () {
      expect(
        resolveAuthRedirect(
          authState: unauthenticated,
          orgState: orgState,
          path: AppRoutes.configurationError,
          backendAvailable: false,
        ),
        isNull,
      );
    });
  });

  group('resolveAuthRedirect con backend degradado (default)', () {
    test('sin configuración remota la navegación de memoria sigue intacta', () {
      expect(
        resolveAuthRedirect(
          authState: unauthenticated,
          orgState: orgState,
          path: AppRoutes.login,
        ),
        isNull,
      );
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: orgState,
          path: AppRoutes.organizationNew,
        ),
        isNull,
      );
    });
  });
}
