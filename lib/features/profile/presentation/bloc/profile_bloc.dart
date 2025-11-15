import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/services/auth_service.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _profileRepository;
  final AuthService _authService;

  ProfileBloc({
    required ProfileRepository profileRepository,
    required AuthService authService,
  })  : _profileRepository = profileRepository,
        _authService = authService,
        super(ProfileInitial()) {

    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfileName>(_onUpdateProfileName);
    on<UpdateProfileRoles>(_onUpdateProfileRoles);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoadProfile(
      LoadProfile event,
      Emitter<ProfileState> emit,
      ) async {
    emit(ProfileLoading());

    try {
      final user = await _profileRepository.getUserProfile(event.userId);

      if (user == null) {
        emit(ProfileError('User not found'));
        return;
      }

      emit(ProfileLoaded(user));
    } catch (e) {
      emit(ProfileError('Failed to load profile: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateProfileName(
      UpdateProfileName event,
      Emitter<ProfileState> emit,
      ) async {
    if (state is! ProfileLoaded) return;

    final currentUser = (state as ProfileLoaded).user;
    emit(ProfileUpdating());

    try {
      await _profileRepository.updateName(currentUser.uid, event.name);

      final updatedUser = currentUser.copyWith(name: event.name);
      emit(ProfileUpdated('Name updated successfully'));
      emit(ProfileLoaded(updatedUser));
    } catch (e) {
      emit(ProfileError('Failed to update name: ${e.toString()}'));
      emit(ProfileLoaded(currentUser));
    }
  }

  Future<void> _onUpdateProfileRoles(
      UpdateProfileRoles event,
      Emitter<ProfileState> emit,
      ) async {
    if (state is! ProfileLoaded) return;

    final currentUser = (state as ProfileLoaded).user;
    emit(ProfileUpdating());

    try {
      if (event.roles.isEmpty) {
        emit(ProfileError('Please select at least one role'));
        emit(ProfileLoaded(currentUser));
        return;
      }

      await _profileRepository.updateRoles(currentUser.uid, event.roles);

      final updatedUser = currentUser.copyWith(roles: event.roles);
      emit(ProfileUpdated('Roles updated successfully'));
      emit(ProfileLoaded(updatedUser));
    } catch (e) {
      emit(ProfileError('Failed to update roles: ${e.toString()}'));
      emit(ProfileLoaded(currentUser));
    }
  }

  Future<void> _onLogoutRequested(
      LogoutRequested event,
      Emitter<ProfileState> emit,
      ) async {
    try {
      await _authService.signOut();
      // Auth state will handle navigation
    } catch (e) {
      emit(ProfileError('Failed to logout: ${e.toString()}'));
    }
  }
}