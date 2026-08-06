import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/control_table/presentation/widgets/control_table_widgets.dart';

void main() {
  testWidgets('muestra marcador, reloj y botones de puntuación', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              ControlTableScoreboard(session: _session()),
              TeamControlPanel(
                team: _session().homeTeam,
                disabled: false,
                onScore: (_) {},
                onCorrectScore: () {},
                onFoul: () {},
                onCorrectFouls: () {},
                onTimeout: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
  });

  testWidgets('finished deja controles en solo lectura', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TeamControlPanel(
          team: _session().homeTeam,
          disabled: true,
          onScore: (_) {},
          onCorrectScore: () {},
          onFoul: () {},
          onCorrectFouls: () {},
          onTimeout: () {},
        ),
      ),
    );

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '+1'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('panel no desborda en ancho móvil', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: TeamControlPanel(
            team: _session().homeTeam,
            disabled: false,
            onScore: (_) {},
            onCorrectScore: () {},
            onFoul: () {},
            onCorrectFouls: () {},
            onTimeout: () {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('posesión no desborda y responde en ancho móvil', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var selected = PossessionSide.none;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PossessionControls(
            disabled: false,
            value: selected,
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Local'));
    await tester.pump();

    expect(selected, PossessionSide.home);
    expect(tester.takeException(), isNull);
  });
}

ControlTableSession _session() {
  final now = DateTime.utc(2026, 7, 29);
  final home = ControlTableTeam(
    organizationId: 'org-test',
    teamId: 'home',
    rosterId: 'roster-home',
    convocationId: 'call-home',
    teamNameSnapshot: 'Local',
    players: [
      ControlTablePlayer(
        organizationId: 'org-test',
        playerId: 'player-1',
        displayNameSnapshot: 'Ana Uno',
        jerseyNumberSnapshot: 7,
        isCaptain: true,
      ),
    ],
    teamFouls: 2,
    timeoutsRemaining: 2,
  );
  final away = ControlTableTeam(
    organizationId: 'org-test',
    teamId: 'away',
    rosterId: 'roster-away',
    convocationId: 'call-away',
    teamNameSnapshot: 'Visitante',
    players: [],
  );
  return ControlTableSession(
    id: 'control-match',
    organizationId: 'org-test',
    matchId: 'match',
    status: ControlTableStatus.ready,
    homeTeam: home,
    awayTeam: away,
    score: const ScoreState(home: 12, away: 9),
    clock: GameClock.regulation(),
    period: const GamePeriod(),
    possession: PossessionSide.none,
    events: const [],
    createdAt: now,
    updatedAt: now,
  );
}
