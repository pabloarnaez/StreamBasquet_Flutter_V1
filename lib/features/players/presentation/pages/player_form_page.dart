import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/player_status.dart';
import '../providers/player_providers.dart';
import '../widgets/player_form.dart';

class PlayerFormPage extends ConsumerStatefulWidget {
  final String? playerId;

  const PlayerFormPage({super.key, this.playerId});

  @override
  ConsumerState<PlayerFormPage> createState() => _PlayerFormPageState();
}

class _PlayerFormPageState extends ConsumerState<PlayerFormPage> {
  final _formKey = GlobalKey<PlayerFormState>();
  bool _saving = false;
  Player? _loadedPlayer;

  @override
  void initState() {
    super.initState();
    if (widget.playerId != null) _loadPlayer();
  }

  Future<void> _loadPlayer() async {
    final repo = ref.read(playerRepositoryProvider);
    final player = await repo.getById(_tenant(), widget.playerId!);
    if (mounted) setState(() => _loadedPlayer = player);
  }

  String _tenant() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));

  Future<void> _save() async {
    final playerData = _formKey.currentState?.save();
    if (playerData == null) return;

    setState(() => _saving = true);
    try {
      if (widget.playerId == null) {
        await ref.read(playerListProvider.notifier).createPlayer(playerData);
      } else {
        final updated = playerData.copyWith(
          status: _loadedPlayer?.status ?? PlayerStatus.activo,
        );
        await ref.read(playerListProvider.notifier).updatePlayer(updated);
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
    final isEdit = widget.playerId != null;
    final isLoadingEdit = isEdit && _loadedPlayer == null;
    final teamsAsync = ref.watch(teamListProvider);
    final teams = teamsAsync.valueOrNull ?? [];

    final teamOptions =
        teams.map((t) => TeamOption(id: t.id, name: t.name)).toList();

    return SBScaffold(
      appBar: SBAppBar(
        title: Text(isEdit ? 'Editar Jugador' : 'Nuevo Jugador'),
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
                      child: PlayerForm(
                        key: _formKey,
                        initialPlayer: _loadedPlayer,
                        teams: teamOptions,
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
