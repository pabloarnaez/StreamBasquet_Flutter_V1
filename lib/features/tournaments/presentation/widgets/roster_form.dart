import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/form/sb_form_section.dart';
import '../../../../shared/widgets/inputs/sb_input.dart';
import '../../domain/entities/roster.dart';
import '../../domain/entities/season.dart';
import '../../domain/enums/roster_status.dart';

class RosterForm extends StatefulWidget {
  final Roster? roster;
  final List<Season> seasons;
  final String? preselectedTeamId;
  final void Function(Roster roster) onSaved;
  final String organizationId;

  const RosterForm({
    super.key,
    this.roster,
    required this.seasons,
    this.preselectedTeamId,
    required this.onSaved,
    required this.organizationId,
  });

  @override
  State<RosterForm> createState() => _RosterFormState();
}

class _RosterFormState extends State<RosterForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late String _seasonId;
  late RosterStatus _status;

  @override
  void initState() {
    super.initState();
    final r = widget.roster;
    _nameController = TextEditingController(text: r?.name ?? '');
    final preselectedSeason =
        widget.seasons.isNotEmpty ? widget.seasons.first.id : '';
    _seasonId = r?.seasonId ?? preselectedSeason;
    _status = r?.status ?? RosterStatus.draft;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final roster = Roster(
      id: widget.roster?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      organizationId: widget.organizationId,
      teamId: widget.roster?.teamId ?? widget.preselectedTeamId ?? '',
      seasonId: _seasonId,
      name: _nameController.text.trim(),
      status: _status,
      isActive: widget.roster?.isActive ?? true,
      createdAt: widget.roster?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    widget.onSaved(roster);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SBFormSection(
            title: 'Información del Plantel',
            child: Column(
              children: [
                SBInput(
                  label: 'Nombre',
                  controller: _nameController,
                  hintText: 'Plantel SBC Primera 2026',
                  validator:
                      (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'El nombre es obligatorio'
                              : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value: _seasonId,
                  decoration: const InputDecoration(labelText: 'Temporada'),
                  items:
                      widget.seasons
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.name),
                            ),
                          )
                          .toList(),
                  onChanged: (v) => setState(() => _seasonId = v ?? ''),
                  validator:
                      (v) =>
                          (v == null || v.isEmpty)
                              ? 'Debe seleccionar una temporada'
                              : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<RosterStatus>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Estado'),
                  items:
                      RosterStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.displayName),
                            ),
                          )
                          .toList(),
                  onChanged:
                      (v) => setState(() => _status = v ?? RosterStatus.draft),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.save),
            label: Text(
              widget.roster != null ? 'Actualizar Plantel' : 'Crear Plantel',
            ),
          ),
        ],
      ),
    );
  }
}
