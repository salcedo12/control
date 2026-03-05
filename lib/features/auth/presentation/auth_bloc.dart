import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../auth/data/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthState.unknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthLogoutRequested>(_onLogout);

    _sub = _repo.authStateChanges().listen((user) {
      add(_AuthUserChanged(user));
    });

    on<_AuthUserChanged>((event, emit) {
      if (event.user == null) {
        emit(const AuthState.unauthenticated());
      } else {
        emit(AuthState.authenticated(event.user!));
      }
    });
  }

  final AuthRepository _repo;
  StreamSubscription<User?>? _sub;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final user = _repo.currentUser;
    emit(
      user == null
          ? const AuthState.unauthenticated()
          : AuthState.authenticated(user),
    );
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repo.signOut();
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
