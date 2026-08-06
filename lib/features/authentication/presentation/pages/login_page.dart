import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/components/buttons/sb_buttons.dart';
import '../../../../core/design_system/components/forms/sb_fields.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/logo/sb_logo.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../../application/controllers/auth_controller.dart';
import '../../domain/enums/auth_failure_type.dart';
import '../../domain/enums/auth_status.dart';

/// Página de inicio de sesión.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(authControllerProvider.notifier);
    final success = await controller.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      _loadOrganizationContext();
      context.go(AppRoutes.inicio);
    }
  }

  Future<void> _loadOrganizationContext() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    await ref
        .read(activeOrganizationControllerProvider.notifier)
        .loadMemberships(user.id);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isSubmitting = authState.status == AuthStatus.authenticating;
    final failure = authState.failureType;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: SBLogo(size: 96)),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Stream Básquet',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SbTextField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'tu@email.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return 'Ingresá tu email';
                        if (!email.contains('@')) return 'Email inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SbTextField(
                      controller: _passwordController,
                      label: 'Contraseña',
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        tooltip:
                            _obscurePassword
                                ? 'Mostrar contraseña'
                                : 'Ocultar contraseña',
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingresá tu contraseña';
                        }
                        return null;
                      },
                    ),
                    if (failure != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      _FailureMessage(failure: failure),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    SbPrimaryButton(
                      label: 'Ingresar',
                      icon: Icons.login,
                      loading: isSubmitting,
                      size: SbButtonSize.large,
                      onPressed: isSubmitting ? null : _submit,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SbTextButton(
                      label: '¿Olvidaste tu contraseña?',
                      onPressed: () => context.go(AppRoutes.forgotPassword),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FailureMessage extends StatelessWidget {
  const _FailureMessage({required this.failure});

  final AuthFailureType failure;

  @override
  Widget build(BuildContext context) {
    final message = switch (failure) {
      AuthFailureType.invalidCredentials => 'Email o contraseña incorrectos',
      AuthFailureType.userDisabled => 'Tu cuenta está deshabilitada',
      AuthFailureType.emailNotVerified => 'Verificá tu email antes de ingresar',
      AuthFailureType.sessionExpired => 'Tu sesión expiró',
      AuthFailureType.sessionUnavailable => 'No hay sesión disponible',
      AuthFailureType.configurationMissing =>
        'El servicio de acceso no está configurado',
      AuthFailureType.networkUnavailable => 'No hay conexión a internet',
      AuthFailureType.unauthorized => 'Operación no autorizada',
      AuthFailureType.unknown => 'Ocurrió un error al iniciar sesión',
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
      ),
    );
  }
}
