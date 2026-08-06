import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../authorization/application/providers/authorization_providers.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../domain/entities/team.dart';
import '../providers/club_providers.dart';
import '../widgets/team_form.dart';

class TeamFormPage extends ConsumerStatefulWidget {
  final String clubId;
  final String? categoryId;
  final String? teamId;

  const TeamFormPage({
    super.key,
    required this.clubId,
    this.categoryId,
    this.teamId,
  });

  @override
  ConsumerState<TeamFormPage> createState() => _TeamFormPageState();
}

class _TeamFormPageState extends ConsumerState<TeamFormPage> {
  final _formKey = GlobalKey<TeamFormState>();
  bool _saving = false;
  Team? _loadedTeam;

  @override
  void initState() {
    super.initState();
    if (widget.teamId != null) _loadTeam();
  }

  Future<void> _loadTeam() async {
    final repo = ref.read(teamRepositoryProvider);
    final team = await repo.getById(_tenant(), widget.teamId!);
    if (mounted) setState(() => _loadedTeam = team);
  }

  String _tenant() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));

  Future<void> _save() async {
    final teamData = _formKey.currentState?.save(
      widget.clubId,
      widget.categoryId,
    );
    if (teamData == null) return;

    setState(() => _saving = true);
    try {
      if (widget.teamId == null) {
        await ref.read(teamListProvider.notifier).createTeam(teamData);
      } else {
        await ref.read(teamListProvider.notifier).updateTeam(teamData);
      }
      if (mounted) context.pop();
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
    final isEdit = widget.teamId != null;
    final isLoadingEdit = isEdit && _loadedTeam == null;
    final categoryId = widget.categoryId ?? _loadedTeam?.categoryId;

    final categoriesAsync = ref.watch(categoryListProvider);
    final categoryName =
        categoriesAsync.valueOrNull
            ?.where((c) => c.id == categoryId)
            .firstOrNull
            ?.name;

    return SBScaffold(
      appBar: SBAppBar(
        title: Text(isEdit ? 'Editar Equipo' : 'Nuevo Equipo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body:
          isLoadingEdit
              ? const SBLoading()
              : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (categoryName != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              child: Text(
                                'Categoría: $categoryName',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          TeamForm(
                            key: _formKey,
                            initialTeam: _loadedTeam,
                            organizationId: _tenant(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _saving ? null : () => context.pop(),
                              child: const Text('Cancelar'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton(
                              onPressed: _saving ? null : _save,
                              child:
                                  _saving
                                      ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                      : const Text('Guardar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
