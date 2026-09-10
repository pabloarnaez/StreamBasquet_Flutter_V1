import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/core/router/app_routes.dart';

void main() {
  group('Rutas GoRouter (deep links)', () {
    test('las rutas principales son estables para refresh y deep links', () {
      expect(AppRoutes.splash, '/');
      expect(AppRoutes.login, '/login');
      expect(AppRoutes.dashboard, '/dashboard');
      expect(AppRoutes.inicio, '/inicio');
      expect(AppRoutes.clubes, '/clubes');
      expect(AppRoutes.equipos, '/equipos');
      expect(AppRoutes.partidos, '/partidos');
      expect(AppRoutes.enVivo, '/en-vivo');
      expect(AppRoutes.perfil, '/perfil');
    });

    test('las rutas internas están bajo /internal', () {
      expect(AppRoutes.designSystem, startsWith('/internal/'));
    });

    test('las rutas paramétricas usan placeholders GoRouter', () {
      expect(AppRoutes.clubDetail, contains(':id'));
      expect(AppRoutes.matchDetail, contains(':matchId'));
      expect(AppRoutes.streaming, contains(':id'));
      expect(AppRoutes.rosterDetail, contains(':rosterId'));
    });

    test('las rutas públicas de live/streaming son accesibles por path', () {
      expect(AppRoutes.enVivo, '/en-vivo');
      expect(AppRoutes.streaming, '/streaming/:id');
    });
  });
}
