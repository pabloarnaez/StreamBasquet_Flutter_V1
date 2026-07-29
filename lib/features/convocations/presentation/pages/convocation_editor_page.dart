import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../domain/entities/convocation.dart';
import '../../domain/enums/convocation_status.dart';
import '../providers/convocation_providers.dart';

class ConvocationEditorPage extends ConsumerStatefulWidget {
  const ConvocationEditorPage({super.key, required this.convocationId});
  final String convocationId;

  @override
  ConsumerState<ConvocationEditorPage> createState() =>
      _ConvocationEditorPageState();
}

class _ConvocationEditorPageState extends ConsumerState<ConvocationEditorPage> {
  final selected = <String>{};
  var query = '';
  var initialized = false;

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(convocationByIdProvider(widget.convocationId))
        .when(
          loading:
              () => _page(
                const SbLoadingIndicator(label: 'Cargando convocatoria'),
              ),
          error:
              (error, _) => _page(
                SbErrorState(
                  title: 'No se pudo cargar la convocatoria',
                  message: '$error',
                ),
              ),
          data: (call) {
            if (call == null) {
              return _page(
                const SbEmptyState(title: 'Convocatoria no encontrada'),
              );
            }
            if (!initialized) {
              selected.addAll(call.players.map((item) => item.membershipId));
              initialized = true;
            }
            return ref
                .watch(eligiblePlayersForRosterProvider(call.rosterId))
                .when(
                  loading:
                      () => _page(
                        const SbLoadingIndicator(
                          label: 'Cargando jugadores elegibles',
                        ),
                        call,
                      ),
                  error:
                      (error, _) => _page(
                        SbErrorState(
                          title: 'No se pudieron cargar los jugadores',
                          message: '$error',
                        ),
                        call,
                      ),
                  data: (eligible) {
                    final visible =
                        eligible
                            .where(
                              (item) => item.player.person.fullName
                                  .toLowerCase()
                                  .contains(query.toLowerCase()),
                            )
                            .toList();
                    return _page(
                      SbResponsiveContainer(
                        maxWidth: SbBreakpoints.desktop,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(SbSpacing.md),
                              child: SbSearchField(
                                hint:
                                    'Buscar · ${selected.length}/${eligible.length}',
                                onChanged:
                                    (value) => setState(() => query = value),
                              ),
                            ),
                            if (call.isEditable)
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: SbSpacing.sm,
                                children: [
                                  SbTextButton(
                                    label: 'Seleccionar todos',
                                    onPressed:
                                        () => setState(
                                          () =>
                                              selected
                                                ..clear()
                                                ..addAll(
                                                  eligible
                                                      .take(12)
                                                      .map(
                                                        (item) =>
                                                            item.membership.id,
                                                      ),
                                                ),
                                        ),
                                  ),
                                  SbTextButton(
                                    label: 'Limpiar',
                                    onPressed: () => setState(selected.clear),
                                  ),
                                ],
                              ),
                            Expanded(
                              child:
                                  visible.isEmpty
                                      ? const SbEmptyState(
                                        title: 'Sin jugadores',
                                        message:
                                            'No hay elegibles que coincidan con la '
                                            'búsqueda.',
                                      )
                                      : ListView.builder(
                                        itemCount: visible.length,
                                        itemBuilder: (context, index) {
                                          final item = visible[index];
                                          final selectedPlayer =
                                              call.players
                                                  .where(
                                                    (player) =>
                                                        player.playerId ==
                                                        item.player.id,
                                                  )
                                                  .firstOrNull;
                                          return CheckboxListTile(
                                            value: selected.contains(
                                              item.membership.id,
                                            ),
                                            onChanged:
                                                call.isEditable
                                                    ? (checked) => setState(() {
                                                      checked == true
                                                          ? selected.add(
                                                            item.membership.id,
                                                          )
                                                          : selected.remove(
                                                            item.membership.id,
                                                          );
                                                    })
                                                    : null,
                                            title: Text(
                                              item.player.person.fullName,
                                            ),
                                            subtitle: Text(
                                              'Dorsal '
                                              '${item.membership.shirtNumber ?? '-'}',
                                            ),
                                            secondary:
                                                selectedPlayer == null ||
                                                        !call.isEditable
                                                    ? null
                                                    : IconButton(
                                                      tooltip:
                                                          selectedPlayer
                                                                  .isCaptain
                                                              ? 'Capitán'
                                                              : 'Designar capitán',
                                                      onPressed:
                                                          () => ref
                                                              .read(
                                                                convocationListProvider
                                                                    .notifier,
                                                              )
                                                              .setCaptain(
                                                                call.id,
                                                                item.player.id,
                                                              ),
                                                      icon: Icon(
                                                        selectedPlayer.isCaptain
                                                            ? Icons.star
                                                            : Icons.star_border,
                                                      ),
                                                    ),
                                          );
                                        },
                                      ),
                            ),
                            _actions(call),
                          ],
                        ),
                      ),
                      call,
                    );
                  },
                );
          },
        );
  }

  Widget _actions(Convocation call) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(SbSpacing.md),
        child:
            call.isEditable
                ? Row(
                  children: [
                    Expanded(
                      child: SbSecondaryButton(
                        label: 'Guardar',
                        onPressed: () => _save(call),
                      ),
                    ),
                    const SizedBox(width: SbSpacing.sm),
                    Expanded(
                      child: SbPrimaryButton(
                        label: 'Confirmar',
                        onPressed: () => _confirm(call),
                      ),
                    ),
                  ],
                )
                : call.status == ConvocationStatus.confirmed
                ? SizedBox(
                  width: double.infinity,
                  child: SbPrimaryButton(
                    label: 'Bloquear para Mesa',
                    icon: Icons.lock,
                    onPressed: () => _lock(call),
                  ),
                )
                : const Text(
                  'Bloqueada · lista para Mesa de Control',
                  textAlign: TextAlign.center,
                ),
      ),
    );
  }

  Future<void> _confirm(Convocation call) async {
    final confirmed =
        await SbConfirmationDialog.show(
          context,
          title: 'Confirmar convocatoria',
          message:
              'Una convocatoria confirmada restringe la edición de jugadores.',
          confirmLabel: 'Confirmar',
        ) ??
        false;
    if (confirmed && await _save(call)) {
      await ref
          .read(convocationListProvider.notifier)
          .transition(call.id, ConvocationStatus.confirmed);
    }
  }

  Future<void> _lock(Convocation call) async {
    final confirmed =
        await SbConfirmationDialog.show(
          context,
          title: 'Bloquear convocatoria',
          message:
              'Esta acción es irreversible y dejará la convocatoria lista '
              'para Mesa de Control.',
          confirmLabel: 'Bloquear',
          destructive: true,
        ) ??
        false;
    if (confirmed) {
      await ref
          .read(convocationListProvider.notifier)
          .transition(call.id, ConvocationStatus.locked);
    }
  }

  Future<bool> _save(Convocation call) async {
    try {
      await ref
          .read(convocationListProvider.notifier)
          .selectPlayers(call.id, selected);
      return true;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
      return false;
    }
  }

  SBScaffold _page(Widget body, [Convocation? call]) => SBScaffold(
    appBar: SBAppBar(
      title: Text(call?.status.displayName ?? 'Convocatoria'),
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: body,
  );
}
