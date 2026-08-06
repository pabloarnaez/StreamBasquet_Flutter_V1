import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/form/sb_form_section.dart';
import '../../../../shared/widgets/inputs/sb_input.dart';
import '../../domain/entities/category.dart';

class CategoryForm extends StatefulWidget {
  final Category? initialCategory;
  final String organizationId;

  const CategoryForm({
    super.key,
    this.initialCategory,
    required this.organizationId,
  });

  @override
  CategoryFormState createState() => CategoryFormState();
}

class CategoryFormState extends State<CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _genderController;
  late final TextEditingController _ageMinController;
  late final TextEditingController _ageMaxController;
  late final TextEditingController _displayOrderController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialCategory?.name);
    _genderController = TextEditingController(
      text: widget.initialCategory?.gender,
    );
    _ageMinController = TextEditingController(
      text: widget.initialCategory?.ageMin?.toString(),
    );
    _ageMaxController = TextEditingController(
      text: widget.initialCategory?.ageMax?.toString(),
    );
    _displayOrderController = TextEditingController(
      text: widget.initialCategory?.displayOrder?.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _genderController.dispose();
    _ageMinController.dispose();
    _ageMaxController.dispose();
    _displayOrderController.dispose();
    super.dispose();
  }

  Category? save(String clubId) {
    if (!_formKey.currentState!.validate()) return null;
    return Category(
      id:
          widget.initialCategory?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      organizationId: widget.organizationId,
      clubId: clubId,
      name: _nameController.text.trim(),
      gender:
          _genderController.text.trim().isEmpty
              ? null
              : _genderController.text.trim(),
      ageMin: int.tryParse(_ageMinController.text.trim()),
      ageMax: int.tryParse(_ageMaxController.text.trim()),
      displayOrder: int.tryParse(_displayOrderController.text.trim()),
      isActive: widget.initialCategory?.isActive ?? true,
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
            description: 'Datos básicos de la categoría',
            child: Column(
              children: [
                SBInput(
                  controller: _nameController,
                  label: 'Nombre de la categoría',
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
                  controller: _genderController,
                  label: 'Género',
                  hintText: 'Ej: Masculino, Femenino, Mixto',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SBFormSection(
            title: 'Rango Etario',
            description: 'Edad mínima y máxima (opcional)',
            child: Row(
              children: [
                Expanded(
                  child: SBInput(
                    controller: _ageMinController,
                    label: 'Edad mínima',
                    hintText: 'Ej: 18',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SBInput(
                    controller: _ageMaxController,
                    label: 'Edad máxima',
                    hintText: 'Ej: 35',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SBFormSection(
            title: 'Orden',
            description: 'Orden de visualización (opcional)',
            child: SBInput(
              controller: _displayOrderController,
              label: 'Orden',
              hintText: 'Ej: 1',
              keyboardType: TextInputType.number,
            ),
          ),
        ],
      ),
    );
  }
}
