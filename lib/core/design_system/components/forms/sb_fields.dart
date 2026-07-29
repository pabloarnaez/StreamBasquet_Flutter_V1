import 'package:flutter/material.dart';

class SbTextField extends StatelessWidget {
  const SbTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.validator,
    this.semanticLabel,
  }) : assert(controller == null || initialValue == null);

  final TextEditingController? controller;
  final String? initialValue;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      textField: true,
      label: semanticLabel ?? label,
      enabled: enabled,
      child: TextFormField(
        controller: controller,
        initialValue: initialValue,
        enabled: enabled,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          errorText: errorText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}

class SbDropdownField<T> extends StatelessWidget {
  const SbDropdownField({
    super.key,
    required this.items,
    this.initialValue,
    this.label,
    this.hint,
    this.enabled = true,
    this.onChanged,
    this.validator,
    this.semanticLabel,
  });

  final List<DropdownMenuItem<T>> items;
  final T? initialValue;
  final String? label;
  final String? hint;
  final bool enabled;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? label,
      enabled: enabled,
      child: DropdownButtonFormField<T>(
        initialValue: initialValue,
        items: items,
        onChanged: enabled ? onChanged : null,
        validator: validator,
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}

class SbSearchField extends StatelessWidget {
  const SbSearchField({
    super.key,
    this.controller,
    this.hint = 'Buscar',
    this.onChanged,
    this.onClear,
    this.semanticLabel = 'Buscar',
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SbTextField(
      controller: controller,
      hint: hint,
      semanticLabel: semanticLabel,
      prefixIcon: const Icon(Icons.search),
      suffixIcon:
          onClear == null
              ? null
              : IconButton(
                onPressed: onClear,
                tooltip: 'Limpiar búsqueda',
                icon: const Icon(Icons.clear),
              ),
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
    );
  }
}
