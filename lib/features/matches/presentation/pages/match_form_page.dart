import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/form/sb_form_section.dart';
import '../../../../shared/widgets/inputs/sb_input.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../domain/entities/match.dart';
import '../../domain/enums/match_status.dart';
import '../providers/match_providers.dart';

class MatchFormPage extends ConsumerStatefulWidget {
  final String? matchId;

  const MatchFormPage({super.key, this.matchId});

  @override
  ConsumerState<MatchFormPage> createState() => _MatchFormPageState();
}

class _MatchFormPageState extends ConsumerState<MatchFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _venueController;
  late final TextEditingController _notesController;

  String? _seasonId;
  String? _homeTeamId;
  String? _awayTeamId;
  DateTime _scheduledAt = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _scheduledTime = const TimeOfDay(hour: 20, minute: 0);

  Match? _existingMatch;
  bool _isLoading = true;

  bool get _isEditing => widget.matchId != null;

  @override
  void initState() {
    super.initState();
    _venueController = TextEditingController();
    _notesController = TextEditingController();
    if (_isEditing) {
      _loadMatch();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadMatch() async {
    final match = await ref.read(matchByIdProvider(widget.matchId!).future);
    if (match != null && mounted) {
      setState(() {
        _existingMatch = match;
        _seasonId = match.seasonId;
        _homeTeamId = match.homeTeamId;
        _awayTeamId = match.awayTeamId;
        _scheduledAt = match.scheduledAt;
        _scheduledTime = TimeOfDay.fromDateTime(match.scheduledAt);
        _venueController.text = match.venue ?? '';
        _notesController.text = match.notes ?? '';
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _venueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null && mounted) {
      setState(() {
        _scheduledAt = DateTime(
          date.year,
          date.month,
          date.day,
          _scheduledTime.hour,
          _scheduledTime.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _scheduledTime,
    );
    if (time != null && mounted) {
      setState(() {
        _scheduledTime = time;
        _scheduledAt = DateTime(
          _scheduledAt.year,
          _scheduledAt.month,
          _scheduledAt.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_seasonId == null) {
      _showError('Debe seleccionar una temporada.');
      return;
    }
    if (_homeTeamId == null) {
      _showError('Debe seleccionar el equipo local.');
      return;
    }
    if (_awayTeamId == null) {
      _showError('Debe seleccionar el equipo visitante.');
      return;
    }
    if (_homeTeamId == _awayTeamId) {
      _showError('El equipo local y visitante deben ser distintos.');
      return;
    }

    final match = Match(
      id:
          _existingMatch?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      organizationId:
          ref.read(activeOrganizationIdProvider) ??
          (throw StateError('Tenant activo requerido.')),
      seasonId: _seasonId!,
      homeTeamId: _homeTeamId!,
      awayTeamId: _awayTeamId!,
      scheduledAt: _scheduledAt,
      venue:
          _venueController.text.trim().isEmpty
              ? null
              : _venueController.text.trim(),
      notes:
          _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
      status: _existingMatch?.status ?? MatchStatus.draft,
      createdAt: _existingMatch?.createdAt,
      updatedAt: _existingMatch?.updatedAt,
    );

    try {
      if (_isEditing) {
        await ref.read(matchListProvider.notifier).updateMatch(match);
      } else {
        await ref.read(matchListProvider.notifier).createMatch(match);
      }
      if (mounted) context.pop();
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SBScaffold(
        appBar: SBAppBar(title: Text('Cargando...')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final seasonsAsync = ref.watch(seasonListProvider);
    final teamsAsync = ref.watch(teamListProvider);
    final seasons = seasonsAsync.valueOrNull ?? [];
    final teams = teamsAsync.valueOrNull ?? [];

    return SBScaffold(
      appBar: SBAppBar(
        title: Text(_isEditing ? 'Editar Partido' : 'Nuevo Partido'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        actions: [TextButton(onPressed: _save, child: const Text('Guardar'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            SBFormSection(
              title: 'Temporada',
              child: DropdownButtonFormField<String>(
                value: _seasonId,
                decoration: const InputDecoration(labelText: 'Temporada'),
                items:
                    seasons
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(s.name),
                          ),
                        )
                        .toList(),
                onChanged: (v) => setState(() => _seasonId = v),
                validator: (v) => v == null ? 'Seleccione una temporada' : null,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SBFormSection(
              title: 'Equipos',
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _homeTeamId,
                    decoration: const InputDecoration(labelText: 'Local'),
                    items:
                        teams
                            .map(
                              (t) => DropdownMenuItem(
                                value: t.id,
                                child: Text(t.name),
                              ),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => _homeTeamId = v),
                    validator: (v) => v == null ? 'Seleccione el local' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    value: _awayTeamId,
                    decoration: const InputDecoration(labelText: 'Visitante'),
                    items:
                        teams
                            .where((t) => t.id != _homeTeamId)
                            .map(
                              (t) => DropdownMenuItem(
                                value: t.id,
                                child: Text(t.name),
                              ),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => _awayTeamId = v),
                    validator:
                        (v) => v == null ? 'Seleccione el visitante' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SBFormSection(
              title: 'Fecha y Hora',
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Fecha'),
                    subtitle: Text(
                      '${_scheduledAt.day}/${_scheduledAt.month}/${_scheduledAt.year}',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: _pickDate,
                  ),
                  ListTile(
                    title: const Text('Hora'),
                    subtitle: Text(_scheduledTime.format(context)),
                    trailing: const Icon(Icons.access_time),
                    onTap: _pickTime,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SBFormSection(
              title: 'Sede',
              child: SBInput(
                controller: _venueController,
                label: 'Sede',
                hintText: 'Ej: Estadio SBC',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SBFormSection(
              title: 'Notas',
              child: TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notas',
                  hintText: 'Información adicional del partido',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
