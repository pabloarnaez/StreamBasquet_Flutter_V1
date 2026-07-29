# Usage guidelines

1. Importar únicamente el barrel `core/design_system/design_system.dart`.
2. Elegir tokens por significado, no por parecido visual.
3. Usar `Theme.of(context).colorScheme` dentro de widgets con tema activo.
4. Mantener un único CTA primario por bloque de decisión.
5. Comunicar estados con texto o icono además de color.
6. Probar light, dark, mobile, tablet y desktop.
7. Mantener componentes específicos del dominio dentro de su feature.

No se deben hardcodear colores, espaciados, radios ni duraciones en componentes
del design system. Una excepción debe documentarse y convertirse en token si se
repite.

Antes de adoptar un componente en una pantalla existente, verificar paridad
funcional, accesibilidad y tests. DS-001 no autoriza migraciones masivas.
