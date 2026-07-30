import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/control_table_models.dart';

class ControlTableScoreboard extends StatelessWidget {
  const ControlTableScoreboard({super.key, required this.session});

  final ControlTableSession session;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Marcador ${session.homeTeam.teamNameSnapshot} ${session.score.home}, '
          '${session.awayTeam.teamNameSnapshot} ${session.score.away}',
      child: SbCard(
        child: Padding(
          padding: const EdgeInsets.all(SbSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _Score(
                name: session.homeTeam.teamNameSnapshot,
                value: session.score.home,
              ),
              Column(
                children: [
                  GameClockDisplay(clock: session.clock),
                  Text('Período ${session.period.current}'),
                ],
              ),
              _Score(
                name: session.awayTeam.teamNameSnapshot,
                value: session.score.away,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.name, required this.value});

  final String name;
  final int value;

  @override
  Widget build(BuildContext context) => Flexible(
    child: Column(
      children: [
        Text(name, textAlign: TextAlign.center),
        Text('$value', style: Theme.of(context).textTheme.displayMedium),
      ],
    ),
  );
}

class GameClockDisplay extends StatelessWidget {
  const GameClockDisplay({super.key, required this.clock});

  final GameClock clock;

  @override
  Widget build(BuildContext context) {
    final minutes = clock.remainingDuration.inMinutes;
    final seconds = clock.remainingDuration.inSeconds.remainder(60);
    return Text(
      '$minutes:${seconds.toString().padLeft(2, '0')}',
      key: const ValueKey('game-clock'),
      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class TeamControlPanel extends StatelessWidget {
  const TeamControlPanel({
    super.key,
    required this.team,
    required this.disabled,
    required this.onScore,
    required this.onCorrectScore,
    required this.onFoul,
    required this.onCorrectFouls,
    required this.onTimeout,
  });

  final ControlTableTeam team;
  final bool disabled;
  final ValueChanged<int> onScore;
  final VoidCallback onCorrectScore;
  final VoidCallback onFoul;
  final VoidCallback onCorrectFouls;
  final VoidCallback onTimeout;

  @override
  Widget build(BuildContext context) => SbCard(
    child: Padding(
      padding: const EdgeInsets.all(SbSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SbSectionHeader(
            title: team.teamNameSnapshot,
            subtitle:
                'Faltas ${team.teamFouls} · Tiempos ${team.timeoutsRemaining}',
          ),
          const SizedBox(height: SbSpacing.md),
          ScoreControls(disabled: disabled, onScore: onScore),
          SbTextButton(
            label: 'Corregir marcador',
            onPressed: disabled ? null : onCorrectScore,
          ),
          const SizedBox(height: SbSpacing.sm),
          TeamFoulControls(disabled: disabled, onAdd: onFoul),
          SbTextButton(
            label: 'Corregir faltas',
            onPressed: disabled ? null : onCorrectFouls,
          ),
          const SizedBox(height: SbSpacing.sm),
          TimeoutControls(
            disabled: disabled || team.timeoutsRemaining == 0,
            onUse: onTimeout,
          ),
          const SizedBox(height: SbSpacing.md),
          Text('${team.players.length} jugadores'),
          ...team.players.map(
            (player) => ListTile(
              dense: true,
              leading: CircleAvatar(
                child: Text(player.jerseyNumberSnapshot?.toString() ?? '–'),
              ),
              title: Text(player.displayNameSnapshot),
              trailing:
                  player.isCaptain
                      ? const Tooltip(
                        message: 'Capitán',
                        child: Icon(Icons.star),
                      )
                      : null,
            ),
          ),
        ],
      ),
    ),
  );
}

class ScoreControls extends StatelessWidget {
  const ScoreControls({
    super.key,
    required this.disabled,
    required this.onScore,
  });

  final bool disabled;
  final ValueChanged<int> onScore;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final points in [1, 2, 3]) ...[
        if (points > 1) const SizedBox(width: SbSpacing.sm),
        Expanded(
          child: SbPrimaryButton(
            label: '+$points',
            onPressed: disabled ? null : () => onScore(points),
          ),
        ),
      ],
    ],
  );
}

class TeamFoulControls extends StatelessWidget {
  const TeamFoulControls({
    super.key,
    required this.disabled,
    required this.onAdd,
  });

  final bool disabled;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => SbSecondaryButton(
    label: 'Agregar falta',
    icon: Icons.sports_handball,
    onPressed: disabled ? null : onAdd,
  );
}

class TimeoutControls extends StatelessWidget {
  const TimeoutControls({
    super.key,
    required this.disabled,
    required this.onUse,
  });

  final bool disabled;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) => SbSecondaryButton(
    label: 'Tiempo muerto',
    icon: Icons.timer_outlined,
    onPressed: disabled ? null : onUse,
    semanticLabel: 'Usar tiempo muerto',
  );
}

class PeriodControls extends StatelessWidget {
  const PeriodControls({
    super.key,
    required this.session,
    required this.disabled,
    required this.onEnd,
    required this.onAdvance,
  });

  final ControlTableSession session;
  final bool disabled;
  final VoidCallback onEnd;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: SbSpacing.sm,
    children: [
      SbSecondaryButton(
        label: 'Finalizar período',
        onPressed: disabled || session.period.isEnded ? null : onEnd,
      ),
      SbPrimaryButton(
        label: 'Siguiente período',
        onPressed: disabled || !session.period.isEnded ? null : onAdvance,
      ),
    ],
  );
}

class PossessionControls extends StatelessWidget {
  const PossessionControls({
    super.key,
    required this.disabled,
    required this.value,
    required this.onChanged,
  });

  final bool disabled;
  final PossessionSide value;
  final ValueChanged<PossessionSide> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 480) {
        return Wrap(
          spacing: SbSpacing.sm,
          runSpacing: SbSpacing.sm,
          children:
              PossessionSide.values
                  .map(
                    (side) => ChoiceChip(
                      label: Text(_label(side)),
                      selected: side == value,
                      onSelected: disabled ? null : (_) => onChanged(side),
                    ),
                  )
                  .toList(),
        );
      }
      return SegmentedButton<PossessionSide>(
        segments: const [
          ButtonSegment(value: PossessionSide.home, label: Text('Local')),
          ButtonSegment(
            value: PossessionSide.none,
            label: Text('Sin posesión'),
          ),
          ButtonSegment(value: PossessionSide.away, label: Text('Visitante')),
        ],
        selected: {value},
        onSelectionChanged:
            disabled ? null : (selection) => onChanged(selection.first),
      );
    },
  );

  String _label(PossessionSide side) => switch (side) {
    PossessionSide.home => 'Local',
    PossessionSide.none => 'Sin posesión',
    PossessionSide.away => 'Visitante',
  };
}

class MatchEventLog extends StatelessWidget {
  const MatchEventLog({super.key, required this.events});

  final List<MatchEvent> events;

  @override
  Widget build(BuildContext context) => SbCard(
    child: Padding(
      padding: const EdgeInsets.all(SbSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SbSectionHeader(title: 'Registro de eventos'),
          const SizedBox(height: SbSpacing.sm),
          if (events.isEmpty)
            const Text('Sin eventos.')
          else
            ...events.reversed
                .take(20)
                .map(
                  (event) => ListTile(
                    dense: true,
                    leading: Text('#${event.sequence}'),
                    title: Text(_eventName(event.type)),
                    subtitle: Text(
                      'P${event.period} · ${event.gameClockRemaining.inMinutes}:'
                      '${event.gameClockRemaining.inSeconds.remainder(60).toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
        ],
      ),
    ),
  );

  String _eventName(MatchEventType type) => switch (type) {
    MatchEventType.sessionCreated => 'Sesión creada',
    MatchEventType.clockStarted => 'Reloj iniciado',
    MatchEventType.clockPaused => 'Reloj pausado',
    MatchEventType.clockResumed => 'Reloj reanudado',
    MatchEventType.scoreAdded => 'Puntos agregados',
    MatchEventType.scoreCorrected => 'Marcador corregido',
    MatchEventType.teamFoulAdded => 'Falta agregada',
    MatchEventType.teamFoulCorrected => 'Faltas corregidas',
    MatchEventType.timeoutUsed => 'Tiempo muerto',
    MatchEventType.possessionChanged => 'Posesión cambiada',
    MatchEventType.periodStarted => 'Período iniciado',
    MatchEventType.periodEnded => 'Período finalizado',
    MatchEventType.periodAdvanced => 'Período avanzado',
    MatchEventType.clockReset => 'Reloj reiniciado',
    MatchEventType.eventUndone => 'Evento deshecho',
    MatchEventType.matchFinished => 'Partido finalizado',
  };
}
