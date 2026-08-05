import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/form/sb_form_section.dart';
import '../../../../shared/widgets/inputs/sb_input.dart';
import '../../domain/entities/dominant_hand.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/player_position.dart';

class PlayerForm extends StatefulWidget {
  final Player? initialPlayer;
  final List<TeamOption> teams;
  final String organizationId;

  const PlayerForm({
    super.key,
    this.initialPlayer,
    required this.teams,
    required this.organizationId,
  });

  @override
  PlayerFormState createState() => PlayerFormState();
}

class TeamOption {
  final String id;
  final String name;
  TeamOption({required this.id, required this.name});
}

class PlayerFormState extends State<PlayerForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _numberController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _documentController;
  late final TextEditingController _nationalityController;
  late final TextEditingController _sportsLicenseController;
  late PlayerPosition? _selectedPosition;
  late DominantHand? _selectedHand;
  late String? _selectedTeamId;

  @override
  void initState() {
    super.initState();
    final p = widget.initialPlayer;
    _firstNameController = TextEditingController(text: p?.person.firstName);
    _lastNameController = TextEditingController(text: p?.person.lastName);
    _numberController = TextEditingController(text: p?.number?.toString());
    _heightController = TextEditingController(text: p?.height?.toString());
    _weightController = TextEditingController(text: p?.weight?.toString());
    _documentController = TextEditingController(text: p?.person.document);
    _nationalityController = TextEditingController(text: p?.person.nationality);
    _sportsLicenseController = TextEditingController(text: p?.sportsLicense);
    _selectedPosition = p?.position;
    _selectedHand = p?.dominantHand;
    _selectedTeamId = p?.teamId;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _numberController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _documentController.dispose();
    _nationalityController.dispose();
    _sportsLicenseController.dispose();
    super.dispose();
  }

  Player? save() {
    if (!_formKey.currentState!.validate()) return null;
    final id =
        widget.initialPlayer?.id ??
        DateTime.now().millisecondsSinceEpoch.toString();
    final personId = widget.initialPlayer?.person.id ?? '${id}_person';
    return Player(
      id: id,
      person: Person(
        id: personId,
        organizationId: widget.organizationId,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        document:
            _documentController.text.trim().isEmpty
                ? null
                : _documentController.text.trim(),
        nationality:
            _nationalityController.text.trim().isEmpty
                ? null
                : _nationalityController.text.trim(),
      ),
      number: int.tryParse(_numberController.text.trim()),
      position: _selectedPosition,
      height: double.tryParse(_heightController.text.trim()),
      weight: double.tryParse(_weightController.text.trim()),
      dominantHand: _selectedHand,
      sportsLicense:
          _sportsLicenseController.text.trim().isEmpty
              ? null
              : _sportsLicenseController.text.trim(),
      teamId: _selectedTeamId,
      organizationId: widget.organizationId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SBFormSection(
            title: 'Datos Personales',
            description: 'Información básica del jugador',
            child: Column(
              children: [
                SBInput(
                  controller: _firstNameController,
                  label: 'Nombre',
                  hintText: 'Ej: Lionel',
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'El nombre es obligatorio';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  controller: _lastNameController,
                  label: 'Apellido',
                  hintText: 'Ej: Pérez',
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'El apellido es obligatorio';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  controller: _documentController,
                  label: 'Documento',
                  hintText: 'Ej: DNI 12345678',
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  controller: _nationalityController,
                  label: 'Nacionalidad',
                  hintText: 'Ej: Argentina',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SBFormSection(
            title: 'Información Deportiva',
            description: 'Datos específicos del jugador',
            child: Column(
              children: [
                SBInput(
                  controller: _numberController,
                  label: 'Dorsal',
                  hintText: 'Ej: 7',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<PlayerPosition?>(
                  initialValue: _selectedPosition,
                  decoration: const InputDecoration(
                    labelText: 'Posición',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Seleccionar...'),
                    ),
                    ...PlayerPosition.values.map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.displayName),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedPosition = v),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: SBInput(
                        controller: _heightController,
                        label: 'Altura (cm)',
                        hintText: 'Ej: 185',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: SBInput(
                        controller: _weightController,
                        label: 'Peso (kg)',
                        hintText: 'Ej: 80',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<DominantHand?>(
                  initialValue: _selectedHand,
                  decoration: const InputDecoration(
                    labelText: 'Mano dominante',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Seleccionar...'),
                    ),
                    ...DominantHand.values.map(
                      (h) => DropdownMenuItem(
                        value: h,
                        child: Text(h.displayName),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedHand = v),
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  controller: _sportsLicenseController,
                  label: 'Licencia deportiva',
                  hintText: 'Ej: LIC-2026-001',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SBFormSection(
            title: 'Asignación',
            description: 'Equipo al que pertenece el jugador',
            child: DropdownButtonFormField<String?>(
              initialValue: _selectedTeamId,
              decoration: const InputDecoration(
                labelText: 'Equipo',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Sin equipo')),
                ...widget.teams.map(
                  (t) => DropdownMenuItem(value: t.id, child: Text(t.name)),
                ),
              ],
              onChanged: (v) => setState(() => _selectedTeamId = v),
            ),
          ),
        ],
      ),
    );
  }
}
