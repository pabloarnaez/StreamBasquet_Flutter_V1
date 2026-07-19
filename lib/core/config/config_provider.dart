import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_config.dart';

/// Provider de Riverpod que expone la configuración global de la app.
final configProvider = Provider<AppConfig>((ref) => AppConfig.current);
