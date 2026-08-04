/// Resultado de validación de un slug.
class SlugValidation {
  const SlugValidation({required this.isValid, this.error});

  final bool isValid;
  final String? error;
}

/// Validador central de slugs de organizaciones.
///
/// Reglas: minúsculas, sin espacios, sin acentos, solo `a-z0-9-`, sin guiones
/// consecutivos ni al inicio/fin, longitud 3-63. No puede coincidir con
/// palabras reservadas de la plataforma.
class SlugValidator {
  const SlugValidator();

  static const int minLength = 3;
  static const int maxLength = 63;

  /// Palabras reservadas que no pueden usarse como slug.
  static const Set<String> reservedWords = {
    'admin',
    'administrator',
    'api',
    'app',
    'auth',
    'dashboard',
    'develop',
    'internal',
    'login',
    'logout',
    'live',
    'matches',
    'org',
    'organization',
    'organizations',
    'root',
    'partidos',
    'public',
    'settings',
    'stream',
    'streaming',
    'support',
    'supabase',
    'system',
    'user',
    'users',
    'www',
  };

  SlugValidation validate(String raw) {
    final slug = raw.trim();

    if (slug.isEmpty) {
      return const SlugValidation(
        isValid: false,
        error: 'El slug no puede estar vacío',
      );
    }
    if (slug != slug.toLowerCase()) {
      return const SlugValidation(
        isValid: false,
        error: 'El slug debe estar en minúsculas',
      );
    }
    if (slug.length < minLength) {
      return SlugValidation(
        isValid: false,
        error: 'El slug debe tener al menos $minLength caracteres',
      );
    }
    if (slug.length > maxLength) {
      return SlugValidation(
        isValid: false,
        error: 'El slug no puede superar los $maxLength caracteres',
      );
    }
    final validPattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
    if (!validPattern.hasMatch(slug)) {
      return const SlugValidation(
        isValid: false,
        error:
            'Usá solo letras minúsculas, números y guiones (sin espacios ni '
            'acentos)',
      );
    }
    if (reservedWords.contains(slug)) {
      return SlugValidation(
        isValid: false,
        error: 'El slug "$slug" está reservado',
      );
    }
    return const SlugValidation(isValid: true);
  }

  /// Normaliza un nombre a un slug base (sin garantizar unicidad).
  String slugify(String name) {
    var slug = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[áàâãä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[íìîï]'), 'i')
        .replaceAll(RegExp(r'[óòôõö]'), 'o')
        .replaceAll(RegExp(r'[úùûü]'), 'u')
        .replaceAll('ñ', 'n');
    slug = slug.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    slug = slug.replaceAll(RegExp(r'^-+|-+$'), '');
    return slug;
  }
}
