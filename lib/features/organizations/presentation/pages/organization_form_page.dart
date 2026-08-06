import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/components/buttons/sb_buttons.dart';
import '../../../../core/design_system/components/forms/sb_fields.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../authentication/application/controllers/auth_controller.dart';
import '../../application/providers/organization_providers.dart';
import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_settings.dart';
import '../../domain/enums/organization_module.dart';
import '../../domain/enums/organization_status.dart';
import '../../domain/enums/subscription_plan.dart';

/// Página para crear una organización nueva (primer tenant).
class OrganizationFormPage extends ConsumerStatefulWidget {
  const OrganizationFormPage({super.key});

  @override
  ConsumerState<OrganizationFormPage> createState() =>
      _OrganizationFormPageState();
}

class _OrganizationFormPageState extends ConsumerState<OrganizationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  final _legalNameController = TextEditingController();
  String? _slugError;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _legalNameController.dispose();
    super.dispose();
  }

  void _onNameChanged(String value) {
    final slugValidator = ref.read(slugValidatorProvider);
    final slug = slugValidator.slugify(value);
    if (slug.isNotEmpty) {
      _slugController.text = slug;
    }
  }

  void _validateSlug() {
    final slugValidator = ref.read(slugValidatorProvider);
    final validation = slugValidator.validate(_slugController.text);
    setState(() => _slugError = validation.isValid ? null : validation.error);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _validateSlug();
    if (_slugError != null) return;

    final exists = await ref
        .read(organizationRepositoryProvider)
        .existsBySlug(_slugController.text);
    if (exists) {
      setState(() => _slugError = 'Ese slug ya está en uso');
      return;
    }

    setState(() => _saving = true);
    final organization = Organization(
      id: 'org-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      slug: _slugController.text.trim().toLowerCase(),
      legalName:
          _legalNameController.text.trim().isEmpty
              ? null
              : _legalNameController.text.trim(),
      status: OrganizationStatus.active,
      subscriptionPlan: SubscriptionPlan.pilot,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final settings = OrganizationSettings(
      organizationId: organization.id,
      displayName: organization.name,
      shortName: organization.slug,
      modules: const {
        OrganizationModule.clubs,
        OrganizationModule.teams,
        OrganizationModule.players,
        OrganizationModule.convocations,
        OrganizationModule.controlTable,
        OrganizationModule.liveFeed,
        OrganizationModule.matches,
        OrganizationModule.seasons,
        OrganizationModule.settings,
      },
      updatedAt: DateTime.now(),
    );
    try {
      await ref
          .read(activeOrganizationControllerProvider.notifier)
          .createOrganization(
            organization: organization,
            settings: settings,
            actorId: ref.read(authControllerProvider).user?.id ?? '',
            idempotencyKey: organization.id,
          );
      if (mounted) context.go(AppRoutes.inicio);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear la organización: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SBScaffold(
      appBar: SBAppBar(
        title: const Text('Nueva organización'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SbTextField(
                controller: _nameController,
                label: 'Nombre',
                hint: 'Asociación de Básquet...',
                textInputAction: TextInputAction.next,
                onChanged: _onNameChanged,
                validator: (value) {
                  final name = value?.trim() ?? '';
                  if (name.isEmpty) return 'Ingresá el nombre';
                  if (name.length < 3) {
                    return 'El nombre debe tener al menos 3 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              SbTextField(
                controller: _slugController,
                label: 'Slug (identificador)',
                hint: 'asociacion-capital',
                helperText:
                    'Se usará en la URL. Minúsculas, números y guiones.',
                errorText: _slugError,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  _validateSlug();
                  _slugController.text = _slugController.text.toLowerCase();
                },
                validator: (value) {
                  final validation = ref
                      .read(slugValidatorProvider)
                      .validate(value ?? '');
                  return validation.isValid ? null : validation.error;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              SbTextField(
                controller: _legalNameController,
                label: 'Razón social (opcional)',
                hint: 'Nombre legal de la entidad',
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.lg),
              SbPrimaryButton(
                label: 'Crear organización',
                icon: Icons.check,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
