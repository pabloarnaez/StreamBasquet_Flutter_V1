import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/form/sb_form_section.dart';
import '../../../../shared/widgets/inputs/sb_input.dart';
import '../../domain/entities/club.dart';

class ClubForm extends StatefulWidget {
  final Club? initialClub;
  final String organizationId;

  const ClubForm({super.key, this.initialClub, required this.organizationId});

  @override
  ClubFormState createState() => ClubFormState();
}

class ClubFormState extends State<ClubForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _shortNameController;
  late final TextEditingController _cityController;
  late final TextEditingController _countryController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialClub?.name);
    _shortNameController = TextEditingController(
      text: widget.initialClub?.shortName,
    );
    _cityController = TextEditingController(text: widget.initialClub?.city);
    _countryController = TextEditingController(
      text: widget.initialClub?.country,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortNameController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Club? save() {
    if (!_formKey.currentState!.validate()) return null;
    return Club(
      id:
          widget.initialClub?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      organizationId: widget.organizationId,
      name: _nameController.text.trim(),
      shortName:
          _shortNameController.text.trim().isEmpty
              ? null
              : _shortNameController.text.trim(),
      city:
          _cityController.text.trim().isEmpty
              ? null
              : _cityController.text.trim(),
      country:
          _countryController.text.trim().isEmpty
              ? null
              : _countryController.text.trim(),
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
            description: 'Datos básicos del club',
            child: Column(
              children: [
                SBInput(
                  controller: _nameController,
                  label: 'Nombre del club',
                  hintText: 'Ej: Stream Básquet Club',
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
                  hintText: 'Ej: SBC',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SBFormSection(
            title: 'Ubicación',
            description: 'Ciudad y país del club (opcional)',
            child: Column(
              children: [
                SBInput(
                  controller: _cityController,
                  label: 'Ciudad',
                  hintText: 'Ej: Buenos Aires',
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  controller: _countryController,
                  label: 'País',
                  hintText: 'Ej: Argentina',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
