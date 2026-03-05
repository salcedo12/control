part of 'profile_cubit.dart';

class ProfileState extends Equatable {
  const ProfileState._({this.profile, this.loading = false, this.error});

  const ProfileState.initial() : this._();
  const ProfileState.loading() : this._(loading: true);
  const ProfileState.loaded(UserProfile p) : this._(profile: p);
  const ProfileState.error(String msg) : this._(error: msg);

  final UserProfile? profile;
  final bool loading;
  final String? error;

  @override
  List<Object?> get props => [profile?.uid, loading, error];
}
