import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/core/config/app_config.dart';
import 'package:stream_basquet/core/config/environment.dart';
import 'package:stream_basquet/core/config/flavors.dart';

void main() {
  group('Configuración web (archivos de web/)', () {
    late String indexPath;
    late String manifestPath;
    late String redirectsPath;

    setUpAll(() {
      indexPath = 'web/index.html';
      manifestPath = 'web/manifest.json';
      redirectsPath = 'web/_redirects';
    });

    test('index.html declara viewport responsive', () {
      final html = File(indexPath).readAsStringSync();
      expect(html, contains('width=device-width'));
      expect(html, contains('initial-scale=1.0'));
      expect(html, contains('lang="es"'));
    });

    test('index.html usa el nombre y la descripción de Stream Básquet', () {
      final html = File(indexPath).readAsStringSync();
      expect(html, contains('<title>Stream Básquet</title>'));
      expect(
        html,
        contains('apple-mobile-web-app-title" content="Stream Básquet"'),
      );
      expect(html, contains('name="description"'));
      expect(html, contains('Stream Básquet: plataforma profesional'));
    });

    test('index.html referencia manifest y favicon', () {
      final html = File(indexPath).readAsStringSync();
      expect(html, contains('href="manifest.json"'));
      expect(html, contains('href="favicon.png"'));
      expect(html, contains('flutter_bootstrap.js'));
    });

    test('manifest.json declara el nombre de Stream Básquet sin secretos', () {
      final manifest = File(manifestPath).readAsStringSync();
      expect(manifest, contains('"name": "Stream Básquet"'));
      expect(manifest, contains('"short_name": "Stream Básquet"'));
      expect(manifest, contains('"start_url": "/"'));
      expect(manifest, contains('"display": "standalone"'));
      expect(manifest.toLowerCase(), isNot(contains('secret')));
      expect(manifest.toLowerCase(), isNot(contains('service_role')));
    });

    test('_redirects provee SPA fallback para deep links', () {
      final redirects = File(redirectsPath).readAsStringSync();
      expect(redirects, contains('/*    /index.html  200'));
    });

    test('no se incluye service role ni claves reales en web/', () {
      final webDir = Directory('web');
      final forbidden = RegExp(
        r'service[_ ]role|supabase[_-]?anon[_ ]?key=\S',
        caseSensitive: false,
      );
      for (final entity in webDir.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.html')) {
          final content = entity.readAsStringSync();
          expect(forbidden.hasMatch(content), isFalse);
        }
      }
    });
  });

  group('Entornos (flavors) para web', () {
    test('development apunta a dev y habilita logs', () {
      const config = DevelopmentConfig();
      expect(config.environment, Environment.development);
      expect(config.apiBaseUrl, 'https://dev.api.streambasquet.com');
      expect(config.enableLogs, isTrue);
      expect(config.enableCrashlytics, isFalse);
    });

    test('staging apunta a staging', () {
      const config = StagingConfig();
      expect(config.environment, Environment.staging);
      expect(config.apiBaseUrl, 'https://staging.api.streambasquet.com');
    });

    test('production apunta a producción y desactiva logs', () {
      const config = ProductionConfig();
      expect(config.environment, Environment.production);
      expect(config.apiBaseUrl, 'https://api.streambasquet.com');
      expect(config.enableLogs, isFalse);
      expect(config.enableCrashlytics, isTrue);
    });

    test('por defecto (sin ENV) se resuelve development', () {
      expect(AppConfig.current.environment, Environment.development);
      expect(AppConfig.current.appName, 'Stream Básquet');
    });

    test('ningún flavor contiene secretos', () {
      const flavors = [
        DevelopmentConfig(),
        StagingConfig(),
        ProductionConfig(),
      ];
      for (final config in flavors) {
        expect(
          config.apiBaseUrl.toLowerCase(),
          isNot(contains('service_role')),
        );
        expect(config.apiBaseUrl.toLowerCase(), isNot(contains('supabase')));
      }
    });
  });
}
