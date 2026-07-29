import 'package:flutter/material.dart';

import '../design_system.dart';

/// Internal, non-product catalog used to inspect DS-001 foundations.
class DesignSystemCatalogPage extends StatefulWidget {
  const DesignSystemCatalogPage({super.key});

  @override
  State<DesignSystemCatalogPage> createState() =>
      _DesignSystemCatalogPageState();
}

class _DesignSystemCatalogPageState extends State<DesignSystemCatalogPage> {
  var _search = '';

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
              const SizedBox(height: SbSpacing.lg),
              const Wrap(
                spacing: SbSpacing.sm,
                runSpacing: SbSpacing.sm,
                children: [
                  SbStatusBadge(label: 'Activo', tone: SbStatusTone.success),
                  SbStatusBadge(label: 'Borrador', tone: SbStatusTone.neutral),
                  SbStatusBadge(label: 'Alerta', tone: SbStatusTone.warning),
                  SbStatusBadge(label: 'Error', tone: SbStatusTone.error),
                ],
              ),
              const SizedBox(height: SbSpacing.lg),
              SbSearchField(
                hint: 'Buscar componente',
                onChanged: (value) => setState(() => _search = value),
              ),
              const SizedBox(height: SbSpacing.md),
              SbCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _search.isEmpty ? 'Acciones' : 'Resultado: $_search',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: SbSpacing.md),
                    Wrap(
                      spacing: SbSpacing.sm,
                      runSpacing: SbSpacing.sm,
                      children: [
                        SbPrimaryButton(label: 'Primaria', onPressed: () {}),
                        SbSecondaryButton(
                          label: 'Secundaria',
                          onPressed: () {},
                        ),
                        SbTextButton(label: 'Texto', onPressed: () {}),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SbSpacing.lg),
              const SbEmptyState(
                title: 'Estado vacío',
                message: 'Ejemplo de feedback reutilizable.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
