import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/form/sb_form_section.dart';
import '../../../../shared/widgets/inputs/sb_input.dart';
import '../../domain/entities/team.dart';

class TeamForm extends StatefulWidget {
  final Team? initialTeam;
  final String organizationId;

  const TeamForm({super.key, this.initialTeam, required this.organizationId});

  @override
  TeamFormState createState() => TeamFormState();
}

class TeamFormState extends State<TeamForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _shortNameController;
  late final TextEditingController _branchController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialTeam?.name);
    _shortNameController = TextEditingController(
      text: widget.initialTeam?.shortName,
    );
    _branchController = TextEditingController(text: widget.initialTeam?.branch);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortNameController.dispose();
    _branchController.dispose();
    super.dispose();
  }

  Team? save(String clubId, String? categoryId) {
    if (!_formKey.currentState!.validate()) return null;
    return Team(
      id:
          widget.initialTeam?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      organizationId: widget.organizationId,
      name: _nameController.text.trim(),
      clubId: clubId,
      categoryId: categoryId ?? widget.initialTeam?.categoryId,
      shortName:
          _shortNameController.text.trim().isEmpty
              ? null
              : _shortNameController.text.trim(),
      branch:
          _branchController.text.trim().isEmpty
              ? null
              : _branchController.text.trim(),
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
            title: 'Información General',
            description: 'Datos básicos del equipo',
            child: Column(
              children: [
                SBInput(
                  controller: _nameController,
                  label: 'Nombre del equipo',
                  hintText: 'Ej: Primera División',
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'El nombre es obligatorio';
                    if (v.trim().length < 2) return 'Mínimo 2 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  controller: _shortNameController,
                  label: 'Nombre corto',
                  hintText: 'Ej: 1ra Div',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SBFormSection(
            title: 'Clasificación',
            description: 'Rama del equipo',
            child: SBInput(
              controller: _branchController,
              label: 'Rama',
              hintText: 'Ej: Masculino, Femenino, Mixto',
            ),
          ),
        ],
      ),
    );
  }
}
