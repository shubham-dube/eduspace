import '../../../auth/domain/models/app_user.dart';

abstract class ProfileState {}

// Initial state
class ProfileInitial extends ProfileState {}

// Loading state
class ProfileLoading extends ProfileState {}

// Profile loaded
class ProfileLoaded extends ProfileState {
  final AppUser user;

  ProfileLoaded(this.user);
}

// Updating profile
class ProfileUpdating extends ProfileState {}

// Profile updated successfully
class ProfileUpdated extends ProfileState {
  final String message;

  ProfileUpdated(this.message);
}

// Error state
class ProfileError extends ProfileState {
  final String message;

  ProfileError(this.message);
}