import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';
import '../../../matches/presentation/providers/match_providers.dart';
import '../../../players/presentation/providers/player_providers.dart';

class InicioPage extends ConsumerWidget {
  const InicioPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clubsAsync = ref.watch(clubListProvider);
    final teamsAsync = ref.watch(teamListProvider);
    final playersAsync = ref.watch(playersProvider);
    final matchesAsync = ref.watch(matchListProvider);

    final isLoading =
        clubsAsync.isLoading ||
        teamsAsync.isLoading ||
        playersAsync.isLoading ||
        matchesAsync.isLoading;

    final clubs = clubsAsync.valueOrNull ?? [];
    final teams = teamsAsync.valueOrNull ?? [];
    final players = playersAsync.valueOrNull ?? [];
    final matches = matchesAsync.valueOrNull ?? [];

    return SBScaffold(
      appBar: const SBAppBar(title: Text('Stream Básquet')),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                children: [
                  Text(
                    'Bienvenido',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Resumen',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.groups,
                          label: 'Clubes',
                          count: clubs.length,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.people_alt,
                          label: 'Equipos',
                          count: teams.length,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.people,
                          label: 'Jugadores',
                          count: players.length,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.event,
                          label: 'Partidos',
                          count: matches.length,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Acceso Rápido',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _QuickAccessButton(
                    icon: Icons.groups,
                    label: 'Ir a Clubes',
                    onTap: () => context.go(AppRoutes.clubes),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _QuickAccessButton(
                    icon: Icons.people_alt,
                    label: 'Ir a Equipos',
                    onTap: () => context.go(AppRoutes.equipos),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _QuickAccessButton(
                    icon: Icons.people,
                    label: 'Ir a Jugadores',
                    onTap: () => context.go(AppRoutes.players),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _QuickAccessButton(
                    icon: Icons.event,
                    label: 'Ir a Partidos',
                    onTap: () => context.go(AppRoutes.partidos),
                  ),
                ],
              ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SBCard(
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: AppSpacing.xs),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _QuickAccessButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAccessButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.tonalIcon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}
