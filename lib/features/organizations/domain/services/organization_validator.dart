import '../entities/organization.dart';
import '../enums/organization_status.dart';
import 'slug_validator.dart';

/// Runtime validation at application boundaries (asserts are not sufficient
/// for release builds).
class OrganizationValidator {
  const OrganizationValidator({this.slugValidator = const SlugValidator()});

  final SlugValidator slugValidator;

  void validate(Organization value) {
    if (value.id.trim().isEmpty) throw ArgumentError('ID requerido.');
    if (value.name.trim().isEmpty) throw ArgumentError('Nombre requerido.');
    final slug = slugValidator.validate(value.slug);
    if (!slug.isValid) throw ArgumentError(slug.error);
    if (!RegExp(
      r'^[A-Za-z_]+(?:/[A-Za-z0-9_+.-]+)+$',
    ).hasMatch(value.timezone)) {
      throw ArgumentError('Timezone IANA invÃ¡lida.');
    }
    if (!RegExp(r'^[a-z]{2}([_-][A-Z]{2})?$').hasMatch(value.locale)) {
      throw ArgumentError('Locale invÃ¡lida.');
    }
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(value.countryCode)) {
      throw ArgumentError('countryCode invÃ¡lido.');
    }
    final color = RegExp(r'^#[0-9A-Fa-f]{6}$');
    if (value.primaryColor != null && !color.hasMatch(value.primaryColor!)) {
      throw ArgumentError('Color primario invÃ¡lido.');
    }
    if (value.secondaryColor != null &&
        !color.hasMatch(value.secondaryColor!)) {
      throw ArgumentError('Color secundario invÃ¡lido.');
    }
    if (value.deletedAt != null &&
        value.status != OrganizationStatus.archived) {
      throw ArgumentError('deletedAt requiere estado archived.');
    }
  }
}
