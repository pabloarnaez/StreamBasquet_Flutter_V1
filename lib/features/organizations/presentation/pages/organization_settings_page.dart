import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/components/buttons/sb_buttons.dart';
import '../../../../core/design_system/components/forms/sb_fields.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../../application/providers/organization_providers.dart';
import '../../domain/entities/organization_settings.dart';
import '../../domain/enums/organization_module.dart';

/// Página de configuración de la organización activa (tenant settings).
class OrganizationSettingsPage extends ConsumerStatefulWidget {
  const OrganizationSettingsPage({super.key});

  @override
  ConsumerState<OrganizationSettingsPage> createState() =>
      _OrganizationSettingsPageState();
}

class _OrganizationSettingsPageState
    extends ConsumerState<OrganizationSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _displayNameController;
  late final TextEditingController _shortNameController;
  OrganizationSettings? _settings;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController();
    _shortNameController = TextEditingController();
    _load();
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _shortNameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final organizationId =
        ref.read(activeOrganizationControllerProvider).activeOrganizationId;
    if (organizationId == null) {
      setState(() => _loading = false);
      return;
    }
    final settings = await ref
        .read(organizationSettingsRepositoryProvider)
        .getByOrganization(organizationId);
    _displayNameController.text = settings?.displayName ?? '';
    _shortNameController.text = settings?.shortName ?? '';
    if (mounted) {
      setState(() {
        _settings = settings;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final organizationId =
        ref.read(activeOrganizationControllerProvider).activeOrganizationId;
    if (organizationId == null) return;

    setState(() => _saving = true);
    final updated = (_settings ??
            OrganizationSettings(organizationId: organizationId))
        .copyWith(
          displayName:
              _displayNameController.text.trim().isEmpty
                  ? null
                  : _displayNameController.text.trim(),
          shortName:
              _shortNameController.text.trim().isEmpty
                  ? null
                  : _shortNameController.text.trim(),
          updatedAt: DateTime.now(),
        );
    try {
      await ref
          .read(organizationSettingsRepositoryProvider)
          .save(updated.organizationId, updated);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Configuración guardada')));
        setState(() => _saving = false);
      }
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: SBLoading());
    if (_settings == null) {
      return SBScaffold(
        appBar: SBAppBar(title: const Text('Configuración')),
        body: Center(
          child: Text(
            'No hay una organización activa.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    final settings = _settings!;
    return SBScaffold(
      appBar: SBAppBar(title: const Text('Configuración de la organización')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: [
            SbTextField(
              controller: _displayNameController,
              label: 'Nombre para mostrar',
              hint: 'Capital',
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            SbTextField(
              controller: _shortNameController,
              label: 'Nombre corto',
              hint: 'ABC',
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Módulos habilitados',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children:
                  OrganizationModule.values
                      .map(
                        (module) => _ModuleChip(
                          module: module,
                          enabled: settings.isModuleEnabled(module),
                        ),
                      )
                      .toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            SbPrimaryButton(
              label: 'Guardar',
              icon: Icons.save_outlined,
              loading: _saving,
              onPressed: _saving ? null : _save,
            ),
            const SizedBox(height: AppSpacing.md),
            SbTextButton(
              label: 'Volver a elegir organización',
              onPressed: () => context.go(AppRoutes.organizations),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleChip extends StatelessWidget {
  const _ModuleChip({required this.module, required this.enabled});

  final OrganizationModule module;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      label: Text(module.code),
      backgroundColor: enabled ? scheme.secondaryContainer : null,
      labelStyle: TextStyle(
        color: enabled ? scheme.onSecondaryContainer : scheme.outline,
      ),
      avatar: Icon(
        enabled ? Icons.check_circle : Icons.circle_outlined,
        size: 16,
        color: enabled ? scheme.primary : scheme.outline,
      ),
    );
  }
}
