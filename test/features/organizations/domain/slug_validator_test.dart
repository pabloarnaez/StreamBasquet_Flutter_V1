import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/organizations/domain/services/slug_validator.dart';

void main() {
  const validator = SlugValidator();

  group('SlugValidator.validate', () {
    test('acepta slugs válidos en minúsculas', () {
      for (final slug in [
        'asociacion-capital',
        'liga-litoral',
        'club123',
        'abc',
        'a-b-c',
      ]) {
        final result = validator.validate(slug);
        expect(result.isValid, isTrue, reason: 'slug "$slug"');
      }
    });

    test('rechaza vacíos y muy cortos', () {
      expect(validator.validate('').isValid, isFalse);
      expect(validator.validate('ab').isValid, isFalse);
    });

    test('rechaza muy largos', () {
      expect(validator.validate('a' * 64).isValid, isFalse);
    });

    test('rechaza mayúsculas, espacios, acentos y símbolos', () {
      for (final slug in [
        'AsociacionCapital',
        'asociacion capital',
        'asociación',
        'asociacion_capital',
        'asociacion..capital',
        '-asociacion',
        'asociacion-',
      ]) {
        expect(
          validator.validate(slug).isValid,
          isFalse,
          reason: 'slug "$slug"',
        );
      }
    });

    test('rechaza palabras reservadas', () {
      for (final slug in ['admin', 'login', 'stream', 'organizations']) {
        final result = validator.validate(slug);
        expect(result.isValid, isFalse, reason: 'slug "$slug"');
        expect(result.error, isNotNull);
      }
    });
  });

  group('SlugValidator.slugify', () {
    test('normaliza nombre a slug base', () {
      expect(
        validator.slugify('Asociación de Básquet Capital'),
        'asociacion-de-basquet-capital',
      );
      expect(validator.slugify('Liga  Provincial!!'), 'liga-provincial');
      expect(validator.slugify('Estación Ñuñoa'), 'estacion-nunoa');
    });
  });
}
