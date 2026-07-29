import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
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
              () => _page(const Center(child: CircularProgressIndicator())),
          error: (error, _) => _page(Center(child: Text('Error: $error'))),
          data: (call) {
            if (call == null) {
              return _page(
                const Center(child: Text('Convocatoria no encontrada')),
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
                        const Center(child: CircularProgressIndicator()),
                        call,
                      ),
                  error:
                      (error, _) =>
                          _page(Center(child: Text('Error: $error')), call),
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
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: TextField(
                              onChanged:
                                  (value) => setState(() => query = value),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search),
                                labelText:
                                    'Buscar · ${selected.length}/'
                                    '${eligible.length}',
                              ),
                            ),
                          ),
                          if (call.isEditable)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextButton(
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
                                  child: const Text('Seleccionar todos'),
                                ),
                                TextButton(
                                  onPressed: () => setState(selected.clear),
                                  child: const Text('Limpiar'),
                                ),
                              ],
                            ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: visible.length,
                              itemBuilder: (context, index) {
                                final item = visible[index];
                                final selectedPlayer =
                                    call.players
                                        .where(
                                          (player) =>
                                              player.playerId == item.player.id,
                                        )
                                        .firstOrNull;
                                return CheckboxListTile(
                                  value: selected.contains(item.membership.id),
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
                                  title: Text(item.player.person.fullName),
                                  subtitle: Text(
                                    'Dorsal ${item.membership.shirtNumber ?? '-'}',
                                  ),
                                  secondary:
                                      selectedPlayer == null || !call.isEditable
                                          ? null
                                          : IconButton(
                                            tooltip:
                                                selectedPlayer.isCaptain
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
        padding: const EdgeInsets.all(AppSpacing.md),
        child:
            call.isEditable
                ? Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _save(call),
                        child: const Text('Guardar'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          if (await _save(call)) {
                            await ref
                                .read(convocationListProvider.notifier)
                                .transition(
                                  call.id,
                                  ConvocationStatus.confirmed,
                                );
                          }
                        },
                        child: const Text('Confirmar'),
                      ),
                    ),
                  ],
                )
                : call.status == ConvocationStatus.confirmed
                ? SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        () => ref
                            .read(convocationListProvider.notifier)
                            .transition(call.id, ConvocationStatus.locked),
                    icon: const Icon(Icons.lock),
                    label: const Text('Bloquear para Mesa'),
                  ),
                )
                : const Text(
                  'Bloqueada · lista para Mesa de Control',
                  textAlign: TextAlign.center,
                ),
      ),
    );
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
