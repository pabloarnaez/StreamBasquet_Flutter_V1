import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../authorization/application/providers/authorization_providers.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../domain/entities/club.dart';
import '../providers/club_providers.dart';
import '../widgets/club_form.dart';

class ClubFormPage extends ConsumerStatefulWidget {
  final String? clubId;

  const ClubFormPage({super.key, this.clubId});

  @override
  ConsumerState<ClubFormPage> createState() => _ClubFormPageState();
}

class _ClubFormPageState extends ConsumerState<ClubFormPage> {
  final _formKey = GlobalKey<ClubFormState>();
  bool _saving = false;
  Club? _loadedClub;

  @override
  void initState() {
    super.initState();
    if (widget.clubId != null) _loadClub();
  }

  Future<void> _loadClub() async {
    final repo = ref.read(clubRepositoryProvider);
    final club = await repo.getById(_tenant(), widget.clubId!);
    if (mounted) setState(() => _loadedClub = club);
  }

  String _tenant() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));

  Future<void> _save() async {
    final clubData = _formKey.currentState?.save();
    if (clubData == null) return;

    setState(() => _saving = true);
    try {
      if (widget.clubId == null) {
        await ref.read(clubListProvider.notifier).createClub(clubData);
      } else {
        await ref.read(clubListProvider.notifier).updateClub(clubData);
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
    final isEdit = widget.clubId != null;
    final isLoadingEdit = isEdit && _loadedClub == null;

    return SBScaffold(
      appBar: SBAppBar(
        title: Text(isEdit ? 'Editar Club' : 'Nuevo Club'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body:
          isLoadingEdit
              ? const SBLoading()
              : isEdit && _loadedClub == null
              ? const SBEmptyState(
                icon: Icons.error_outline,
                message: 'Club no encontrado',
              )
              : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: ClubForm(
                        key: _formKey,
                        initialClub: _loadedClub,
                        organizationId: _tenant(),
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
