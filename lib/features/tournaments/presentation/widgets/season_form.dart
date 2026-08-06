import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/form/sb_form_section.dart';
import '../../../../shared/widgets/inputs/sb_input.dart';
import '../../domain/entities/season.dart';
import '../../domain/enums/season_status.dart';

class SeasonForm extends StatefulWidget {
  final Season? season;
  final void Function(Season season) onSaved;
  final String organizationId;

  const SeasonForm({
    super.key,
    this.season,
    required this.onSaved,
    required this.organizationId,
  });

  @override
  State<SeasonForm> createState() => _SeasonFormState();
}

class _SeasonFormState extends State<SeasonForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;
  late SeasonStatus _status;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final s = widget.season;
    _nameController = TextEditingController(text: s?.name ?? '');
    _startDateController = TextEditingController(
      text:
          s != null
              ? '${s.startDate.year}-${_pad(s.startDate.month)}-${_pad(s.startDate.day)}'
              : '',
    );
    _endDateController = TextEditingController(
      text:
          s != null
              ? '${s.endDate.year}-${_pad(s.endDate.month)}-${_pad(s.endDate.day)}'
              : '',
    );
    _status = s?.status ?? SeasonStatus.draft;
    _isActive = s?.isActive ?? true;
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  @override
  void dispose() {
    _nameController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final startDate = DateTime.tryParse(_startDateController.text);
    final endDate = DateTime.tryParse(_endDateController.text);
    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresá fechas válidas en formato AAAA-MM-DD'),
        ),
      );
      return;
    }
    if (!startDate.isBefore(endDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La fecha de inicio debe ser anterior a la fecha de finalización',
          ),
        ),
      );
      return;
    }
    final season = Season(
      id: widget.season?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      organizationId: widget.organizationId,
      name: _nameController.text.trim(),
      startDate: startDate,
      endDate: endDate,
      status: _status,
      isActive: _isActive,
      createdAt: widget.season?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    widget.onSaved(season);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SBFormSection(
            title: 'Información de la Temporada',
            child: Column(
              children: [
                SBInput(
                  label: 'Nombre',
                  controller: _nameController,
                  hintText: 'Temporada 2026',
                  validator:
                      (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'El nombre es obligatorio'
                              : null,
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  label: 'Fecha de inicio',
                  controller: _startDateController,
                  hintText: '2026-01-01',
                  keyboardType: TextInputType.datetime,
                  validator:
                      (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'La fecha de inicio es obligatoria'
                              : null,
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  label: 'Fecha de finalización',
                  controller: _endDateController,
                  hintText: '2026-12-31',
                  keyboardType: TextInputType.datetime,
                  validator:
                      (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'La fecha de finalización es obligatoria'
                              : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<SeasonStatus>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Estado'),
                  items:
                      SeasonStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.displayName),
                            ),
                          )
                          .toList(),
                  onChanged:
                      (v) => setState(() => _status = v ?? SeasonStatus.draft),
                ),
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  title: const Text('Activa'),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.save),
            label: Text(
              widget.season != null
                  ? 'Actualizar Temporada'
                  : 'Crear Temporada',
            ),
          ),
        ],
      ),
    );
  }
}
