import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../application/providers/control_table_providers.dart';
import '../../domain/entities/control_table_models.dart';
import '../widgets/control_table_widgets.dart';

class ControlTablePage extends ConsumerStatefulWidget {
  const ControlTablePage({super.key, required this.matchId});

  final String matchId;

  @override
  ConsumerState<ControlTablePage> createState() => _ControlTablePageState();
}

class _ControlTablePageState extends ConsumerState<ControlTablePage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final session =
          ref.read(controlTableControllerProvider(widget.matchId)).valueOrNull;
      if (session?.clock.status == GameClockStatus.running) {
        ref
            .read(controlTableControllerProvider(widget.matchId).notifier)
            .tick();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(
      controlTableControllerProvider(widget.matchId),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesa de control'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: sessionAsync.when(
        loading: () => const SbLoadingIndicator(label: 'Preparando mesa'),
        error:
            (error, _) => SbErrorState(
              title: 'No se pudo abrir la mesa',
              message: '$error',
              onRetry:
                  () => ref.invalidate(
                    controlTableControllerProvider(widget.matchId),
                  ),
            ),
        data: (session) => _content(context, session),
      ),
    );
  }

  Widget _content(BuildContext context, ControlTableSession session) {
    final controller = ref.read(
      controlTableControllerProvider(widget.matchId).notifier,
    );
    final disabled = session.isFinished;
    final panels = [
      TeamControlPanel(
        team: session.homeTeam,
        disabled: disabled,
        onScore:
            (points) => _run(
              () => controller.addScore(session.homeTeam.teamId, points),
            ),
        onCorrectScore:
            () => _correctValue(
              title: 'Corregir marcador local',
              current: session.score.home,
              action:
                  (value) =>
                      controller.correctScore(session.homeTeam.teamId, value),
            ),
        onFoul:
            () => _run(() => controller.addTeamFoul(session.homeTeam.teamId)),
        onCorrectFouls:
            () => _correctValue(
              title: 'Corregir faltas locales',
              current: session.homeTeam.teamFouls,
              action:
                  (value) => controller.correctTeamFouls(
                    session.homeTeam.teamId,
                    value,
                  ),
            ),
        onTimeout:
            () => _run(() => controller.useTimeout(session.homeTeam.teamId)),
      ),
      TeamControlPanel(
        team: session.awayTeam,
        disabled: disabled,
        onScore:
            (points) => _run(
              () => controller.addScore(session.awayTeam.teamId, points),
            ),
        onCorrectScore:
            () => _correctValue(
              title: 'Corregir marcador visitante',
              current: session.score.away,
              action:
                  (value) =>
                      controller.correctScore(session.awayTeam.teamId, value),
            ),
        onFoul:
            () => _run(() => controller.addTeamFoul(session.awayTeam.teamId)),
        onCorrectFouls:
            () => _correctValue(
              title: 'Corregir faltas visitantes',
              current: session.awayTeam.teamFouls,
              action:
                  (value) => controller.correctTeamFouls(
                    session.awayTeam.teamId,
                    value,
                  ),
            ),
        onTimeout:
            () => _run(() => controller.useTimeout(session.awayTeam.teamId)),
      ),
    ];
    return SbResponsiveContainer(
      child: ListView(
        children: [
          Row(
            children: [
              Expanded(
                child: SbSectionHeader(
                  title: 'Partido en vivo',
                  subtitle: 'Estado: ${session.status.name}',
                ),
              ),
              SbStatusBadge(label: session.status.name),
            ],
          ),
          const SizedBox(height: SbSpacing.md),
          ControlTableScoreboard(session: session),
          const SizedBox(height: SbSpacing.md),
          _clockControls(session, controller),
          const SizedBox(height: SbSpacing.md),
          PossessionControls(
            disabled: disabled,
            value: session.possession,
            onChanged: (side) => _run(() => controller.changePossession(side)),
          ),
          const SizedBox(height: SbSpacing.md),
          LayoutBuilder(
            builder:
                (context, constraints) =>
                    constraints.maxWidth >= 800
                        ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: panels[0]),
                            const SizedBox(width: SbSpacing.md),
                            Expanded(child: panels[1]),
                          ],
                        )
                        : Column(
                          children: [
                            panels[0],
                            const SizedBox(height: SbSpacing.md),
                            panels[1],
                          ],
                        ),
          ),
          const SizedBox(height: SbSpacing.md),
          PeriodControls(
            session: session,
            disabled: disabled,
            onEnd:
                () => _confirm(
                  title: 'Finalizar período',
                  message: 'El reloj se detendrá y el período quedará cerrado.',
                  action: controller.endPeriod,
                ),
            onAdvance: () => _run(controller.advancePeriod),
          ),
          const SizedBox(height: SbSpacing.md),
          Wrap(
            spacing: SbSpacing.sm,
            children: [
              SbSecondaryButton(
                label: 'Deshacer último',
                icon: Icons.undo,
                onPressed:
                    disabled
                        ? null
                        : () => _confirm(
                          title: 'Deshacer evento',
                          message:
                              'Se restaurará el estado anterior y quedará auditado.',
                          action: controller.undoLastEvent,
                        ),
              ),
              SbPrimaryButton(
                label: session.isFinished ? 'Partido finalizado' : 'Finalizar',
                icon: Icons.flag,
                onPressed:
                    disabled
                        ? null
                        : () => _confirm(
                          title: 'Finalizar partido',
                          message:
                              'La mesa quedará en modo solo lectura. Esta acción no se revierte.',
                          action: controller.finishMatch,
                        ),
              ),
            ],
          ),
          const SizedBox(height: SbSpacing.md),
          MatchEventLog(events: session.events),
        ],
      ),
    );
  }

  Widget _clockControls(
    ControlTableSession session,
    ControlTableController controller,
  ) {
    final running = session.clock.status == GameClockStatus.running;
    return Wrap(
      spacing: SbSpacing.sm,
      children: [
        SbPrimaryButton(
          label: running ? 'En marcha' : 'Iniciar / reanudar',
          icon: Icons.play_arrow,
          onPressed:
              session.isFinished || running
                  ? null
                  : () => _run(controller.resumeClock),
        ),
        SbSecondaryButton(
          label: 'Pausar',
          icon: Icons.pause,
          onPressed:
              session.isFinished || !running
                  ? null
                  : () => _run(controller.pauseClock),
        ),
        SbTextButton(
          label: 'Reiniciar reloj',
          onPressed:
              session.isFinished
                  ? null
                  : () => _confirm(
                    title: 'Reiniciar reloj',
                    message: 'Volverá a la duración inicial del período.',
                    action: controller.resetClock,
                  ),
        ),
      ],
    );
  }

  Future<void> _confirm({
    required String title,
    required String message,
    required Future<void> Function() action,
  }) async {
    final confirmed = await SbConfirmationDialog.show(
      context,
      title: title,
      message: message,
      confirmLabel: 'Confirmar',
    );
    if (confirmed == true && mounted) await _run(action);
  }

  Future<void> _correctValue({
    required String title,
    required int current,
    required Future<void> Function(int) action,
  }) async {
    final textController = TextEditingController(text: '$current');
    final value = await showDialog<int>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(title),
            content: TextField(
              controller: textController,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nuevo valor'),
            ),
            actions: [
              SbTextButton(
                label: 'Cancelar',
                onPressed: () => Navigator.pop(dialogContext),
              ),
              FilledButton(
                onPressed: () {
                  final parsed = int.tryParse(textController.text);
                  if (parsed != null && parsed >= 0) {
                    Navigator.pop(dialogContext, parsed);
                  }
                },
                child: const Text('Confirmar'),
              ),
            ],
          ),
    );
    textController.dispose();
    if (value != null && mounted) await _run(() => action(value));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}
