import '../../data/models/store_profile.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileSuccess extends ProfileState {
  final StoreProfile profile;
  ProfileSuccess(this.profile);
}

class ProfileUpdating extends ProfileState {
  final StoreProfile profile;
  ProfileUpdating(this.profile);
}

class ProfileFailure extends ProfileState {
  final String message;
  ProfileFailure(this.message);
}
