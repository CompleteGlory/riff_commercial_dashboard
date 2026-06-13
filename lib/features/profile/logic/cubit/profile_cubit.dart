import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/repos/profile_repo.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo _repo;
  ProfileCubit(this._repo) : super(ProfileInitial());

  Future<void> loadProfile() async {
    emit(ProfileLoading());
    try {
      final profile = await _repo.getProfile();
      emit(ProfileSuccess(profile));
    } catch (e) {
      emit(ProfileFailure(e.toString()));
    }
  }

  Future<void> updateProfile({String? storeName, XFile? logoFile}) async {
    final current = state;
    if (current is! ProfileSuccess) return;
    emit(ProfileUpdating(current.profile));
    try {
      final updated = await _repo.updateProfile(
        storeName: storeName,
        logoFile: logoFile,
      );
      emit(ProfileSuccess(updated));
    } catch (e) {
      emit(ProfileSuccess(current.profile));
      // re-emit success so UI stays, but rethrow so the screen can show a snackbar
      rethrow;
    }
  }
}
