import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/application/controllers/auth_controller.dart';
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
