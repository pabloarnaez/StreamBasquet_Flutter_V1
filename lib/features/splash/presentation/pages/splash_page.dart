import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../authentication/application/controllers/auth_controller.dart';
import '../../../authentication/domain/enums/auth_failure_type.dart';
import '../../../authentication/domain/enums/auth_status.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/logo/sb_logo.dart';

/// Splash screen displayed on application launch.
///
/// Restaura la sesión persistida y deja que el router redirija según el estado
/// de autenticación.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _restoreStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
  }

  Future<void> _restore() async {
    if (_restoreStarted) return;
    _restoreStarted = true;
    await ref.read(authControllerProvider.notifier).restoreSession();
    if (!mounted) return;
    final authState = ref.read(authControllerProvider);
    final user = authState.user;
    if (authState.status == AuthStatus.authenticated && user != null) {
      try {
        await ref
            .read(activeOrganizationControllerProvider.notifier)
            .loadMemberships(user.id);
      } catch (_) {
        // El guard del router redirige si el contexto no pudo resolverse.
      }
      if (!mounted) return;
      context.go(AppRoutes.inicio);
      return;
    }
    if (authState.status == AuthStatus.error &&
        authState.failureType == AuthFailureType.sessionExpired) {
      if (!mounted) return;
      context.go(AppRoutes.sessionExpired);
      return;
    }
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SBLogo(size: 110),
            SizedBox(height: 24),
            Text(
              'Stream Básquet',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 32),
            SBLoading(),
          ],
        ),
      ),
    );
  }
}
