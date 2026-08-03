import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Contenedor global del router.
///
/// Permite que los redirects del GoRouter lean y reaccionen a los providers de
/// autenticación sin depender de un widget. La app usa este mismo contenedor
/// como raíz ([UncontrolledProviderScope]).
ProviderContainer routerContainer = ProviderContainer();

/// Notifica al router que debe re-evaluar redirects tras cambios de estado.
class RouterRefreshListenable extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final RouterRefreshListenable routerRefresh = RouterRefreshListenable();
