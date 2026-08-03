import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/enums/auth_failure_type.dart';
import '../../domain/enums/auth_status.dart';

/// Estado inmutable del controlador de autenticación.
class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.session,
    this.failureType,
  });

  final AuthStatus status;
  final AuthUser? user;
  final AuthSession? session;
  final AuthFailureType? failureType;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isBusy =>
      status == AuthStatus.authenticating ||
      status == AuthStatus.refreshing ||
      status == AuthStatus.signingOut;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    AuthSession? session,
    AuthFailureType? failureType,
    bool clearFailure = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      session: session ?? this.session,
      failureType: clearFailure ? null : failureType ?? this.failureType,
    );
  }

  @override
  List<Object?> get props => [status, user, session, failureType];
}
