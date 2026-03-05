import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/profile_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repo) : super(const ProfileState.initial());
  final ProfileRepository _repo;

  Future<void> load(String uid) async {
    emit(const ProfileState.loading());
    try {
      final profile = await _repo.getProfile(uid);
      emit(ProfileState.loaded(profile));
    } catch (e) {
      emit(ProfileState.error(e.toString()));
    }
  }
}
