import 'package:flutter/material.dart';

import '../design_system.dart';

/// Internal, non-product catalog used to inspect DS-001.
class DesignSystemCatalogPage extends StatefulWidget {
  const DesignSystemCatalogPage({super.key});

  @override
  State<DesignSystemCatalogPage> createState() =>
      _DesignSystemCatalogPageState();
}

class _DesignSystemCatalogPageState extends State<DesignSystemCatalogPage> {
  String? _dropdownValue;
  var _dialogResult = 'Sin interacción';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stream Básquet Design System')),
      body: SingleChildScrollView(
        child: SbResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SbSectionHeader(
                title: 'DS-001 Foundations',
                subtitle: 'Catálogo interno de tokens y componentes base.',
              ),
              const SizedBox(height: SbSpacing.xl),
              const _CatalogSection(
                title: 'Paleta',
                child: Wrap(
                  spacing: SbSpacing.sm,
                  runSpacing: SbSpacing.sm,
                  children: [
                    _ColorSwatch('Primary', SbColors.primary),
                    _ColorSwatch('Secondary', SbColors.secondary),
                    _ColorSwatch('Success', SbColors.success),
                    _ColorSwatch('Warning', SbColors.warning),
                    _ColorSwatch('Error', SbColors.error),
                    _ColorSwatch('Info', SbColors.info),
                    _ColorSwatch('Surface', SbColors.surface),
                    _ColorSwatch('Container', SbColors.surfaceContainer),
                    _ColorSwatch('Elevated', SbColors.surfaceElevated),
                    _ColorSwatch('Text', SbColors.textPrimary),
                    _ColorSwatch('Border', SbColors.border),
                    _ColorSwatch('Disabled', SbColors.disabled),
                  ],
                ),
              ),
              _CatalogSection(
                title: 'Tipografías',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Display',
                      style: SbTypography.display(Theme.of(context).textTheme),
                    ),
                    Text(
                      'Headline',
                      style: SbTypography.headline(Theme.of(context).textTheme),
                    ),
                    Text(
                      'Title',
                      style: SbTypography.title(Theme.of(context).textTheme),
                    ),
                    Text(
                      'Body',
                      style: SbTypography.body(Theme.of(context).textTheme),
                    ),
                    Text(
                      'Label',
                      style: SbTypography.label(Theme.of(context).textTheme),
                    ),
                    Text('88:88', style: SbTypography.numericDisplay(context)),
                  ],
                ),
              ),
              const _CatalogSection(
                title: 'Espaciados y radios',
                child: Wrap(
                  spacing: SbSpacing.sm,
                  runSpacing: SbSpacing.sm,
                  children: [
                    _TokenBox('xs · 4', SbSpacing.xs, SbRadius.small),
                    _TokenBox('sm · 8', SbSpacing.sm, SbRadius.medium),
                    _TokenBox('md · 16', SbSpacing.md, SbRadius.large),
                    _TokenBox('lg · 24', SbSpacing.lg, SbRadius.extraLarge),
                    _TokenBox('xxxl · 64', SbSpacing.xxxl, SbRadius.full),
                  ],
                ),
              ),
              _CatalogSection(
                title: 'Botones',
                child: Wrap(
                  spacing: SbSpacing.sm,
                  runSpacing: SbSpacing.sm,
                  children: [
                    SbPrimaryButton(label: 'Primario', onPressed: () {}),
                    SbSecondaryButton(label: 'Secundario', onPressed: () {}),
                    SbTextButton(label: 'Texto', onPressed: () {}),
                    SbIconButton(
                      icon: Icons.favorite_outline,
                      tooltip: 'Favorito',
                      onPressed: () {},
                    ),
                    const SbPrimaryButton(
                      label: 'Deshabilitado',
                      onPressed: null,
                    ),
                    const SbPrimaryButton(
                      label: 'Guardando',
                      onPressed: null,
                      loading: true,
                    ),
                  ],
                ),
              ),
              _CatalogSection(
                title: 'Formularios',
                child: Column(
                  children: [
                    const SbTextField(
                      label: 'Nombre',
                      hint: 'Ingresá un nombre',
                    ),
                    const SizedBox(height: SbSpacing.md),
                    SbDropdownField<String>(
                      label: 'Estado',
                      initialValue: _dropdownValue,
                      items: const [
                        DropdownMenuItem(
                          value: 'active',
                          child: Text('Activo'),
                        ),
                        DropdownMenuItem(
                          value: 'inactive',
                          child: Text('Inactivo'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _dropdownValue = value);
                      },
                    ),
                    const SizedBox(height: SbSpacing.md),
                    const SbSearchField(hint: 'Buscar componente'),
                    const SizedBox(height: SbSpacing.md),
                    const SbTextField(
                      label: 'Con error',
                      errorText: 'Revisá este campo',
                    ),
                  ],
                ),
              ),
              const _CatalogSection(
                title: 'Cards y badges',
                child: SbCard(
                  child: Wrap(
                    spacing: SbSpacing.sm,
                    runSpacing: SbSpacing.sm,
                    children: [
                      SbStatusBadge(
                        label: 'Activo',
                        tone: SbStatusTone.success,
                      ),
                      SbStatusBadge(
                        label: 'Información',
                        tone: SbStatusTone.info,
                      ),
                      SbStatusBadge(
                        label: 'Pendiente',
                        tone: SbStatusTone.warning,
                      ),
                      SbStatusBadge(label: 'Error', tone: SbStatusTone.error),
                    ],
                  ),
                ),
              ),
              const _CatalogSection(
                title: 'Estados vacíos, errores y loading',
                child: Column(
                  children: [
                    SbEmptyState(
                      title: 'Sin resultados',
                      message: 'Probá cambiando los filtros.',
                    ),
                    SbErrorState(
                      title: 'No pudimos cargar',
                      message: 'Intentá nuevamente.',
                    ),
                    SbLoadingIndicator(label: 'Cargando catálogo'),
                  ],
                ),
              ),
              _CatalogSection(
                title: 'Diálogos',
                child: Row(
                  children: [
                    SbSecondaryButton(
                      label: 'Abrir confirmación',
                      onPressed: () async {
                        final result = await SbConfirmationDialog.show(
                          context,
                          title: 'Confirmar acción',
                          message: 'Esta es una confirmación de ejemplo.',
                          confirmLabel: 'Confirmar',
                        );
                        if (mounted) {
                          setState(() => _dialogResult = '$result');
                        }
                      },
                    ),
                    const SizedBox(width: SbSpacing.md),
                    Flexible(child: Text(_dialogResult)),
                  ],
                ),
              ),
              _CatalogSection(
                title: 'Filtros',
                child: SbFilterBar(
                  onClear: () {},
                  children: const [
                    FilterChip(label: Text('Activos'), onSelected: null),
                    FilterChip(label: Text('Locales'), onSelected: null),
                  ],
                ),
              ),
              _CatalogSection(
                title: 'Responsive',
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final device =
                        SbBreakpoints.isMobile(width)
                            ? 'Mobile'
                            : SbBreakpoints.isTablet(width)
                            ? 'Tablet'
                            : SbBreakpoints.isDesktop(width)
                            ? 'Desktop'
                            : 'Wide';
                    return SbCard(
                      child: Text('$device · ${width.round()} px disponibles'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogSection extends StatelessWidget {
  const _CatalogSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SbSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SbSectionHeader(title: title),
          const SizedBox(height: SbSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: SbColors.border),
              borderRadius: SbRadius.mediumBorder,
            ),
          ),
          const SizedBox(height: SbSpacing.xs),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _TokenBox extends StatelessWidget {
  const _TokenBox(this.label, this.padding, this.radius);

  final String label;
  final double padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding.clamp(SbSpacing.xs, SbSpacing.lg)),
        child: Text(label),
      ),
    );
  }
}
