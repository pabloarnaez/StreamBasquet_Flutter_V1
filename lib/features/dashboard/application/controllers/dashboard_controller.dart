import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/domain/entities/dashboard_section_state.dart';
import '../../../dashboard/domain/entities/dashboard_snapshot.dart';
import '../providers/dashboard_providers.dart';

/// Controlador del dashboard institucional.
///
/// Previene dobles refrescos y descarta resultados obsoletos cuando el tenant
/// cambia durante la carga (guarda A→B→A en [DashboardRepository]).
class DashboardController extends AutoDisposeAsyncNotifier<DashboardSnapshot> {
  bool _refreshing = false;

  @override
  Future<DashboardSnapshot> build() {
    final context = ref.watch(dashboardContextProvider);
    if (context == null) {
      return Future.value(
        DashboardSnapshot(
          tenantId: null,
          generatedAt: DateTime.now(),
          sections: const {},
        ),
      );
    }
    return ref.watch(dashboardRepositoryProvider).getDashboard(context);
  }

  /// Refresca el dashboard evitando dobles llamadas concurrentes.
  Future<void> refresh() async {
    if (_refreshing) return;
    final context = ref.read(dashboardContextProvider);
    if (context == null) return;
    _refreshing = true;
    try {
      ref.invalidateSelf();
      await future;
    } finally {
      _refreshing = false;
    }
  }

  /// Reintenta la sección [section] que falló con carga parcial.
  Future<void> retrySection(DashboardSection section) async {
    await refresh();
  }
}
