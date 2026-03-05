import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../auth/data/auth_repository.dart';

class LoginState extends Equatable {
  const LoginState({this.loading = false, this.error});
  final bool loading;
  final String? error;

  @override
  List<Object?> get props => [loading, error];
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repo) : super(const LoginState());
  final AuthRepository _repo;

  Future<void> submit(String email, String password) async {
    emit(const LoginState(loading: true));
    try {
      await _repo.signIn(email.trim(), password);
      emit(const LoginState(loading: false));
    } catch (e) {
      emit(LoginState(loading: false, error: e.toString()));
    }
  }
}
