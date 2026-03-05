part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {}

final class AuthLogoutRequested extends AuthEvent {}

final class _AuthUserChanged extends AuthEvent {
  _AuthUserChanged(this.user);
  final User? user;

  @override
  List<Object?> get props => [user?.uid];
}
