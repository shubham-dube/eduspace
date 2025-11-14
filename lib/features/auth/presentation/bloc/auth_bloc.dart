import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/models/app_user.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/services/auth_service.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;
  final UserRepository _userRepository;

  AuthBloc({
    required AuthService authService,
    required UserRepository userRepository,
  })  : _authService = authService,
        _userRepository = userRepository,
        super(AuthInitial()) {

    // Register event handlers
    on<AuthStatusChecked>(_onAuthStatusChecked);
    on<SignInWithGoogleRequested>(_onSignInWithGoogle);
    on<SignOutRequested>(_onSignOut);
    on<UpdateUserRoles>(_onUpdateUserRoles);

    // Check auth status on initialization
    add(AuthStatusChecked());
  }

  // Check if user is already signed in
  Future<void> _onAuthStatusChecked(
      AuthStatusChecked event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    try {
      final firebaseUser = _authService.currentUser;

      if (firebaseUser == null) {
        emit(Unauthenticated());
        return;
      }

      // Check if user exists in Firestore
      final userExists = await _userRepository.userExists(firebaseUser.uid);

      if (!userExists) {
        // Create new user in Firestore
        final newUser = AppUser.fromFirebaseUser(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'User',
          email: firebaseUser.email ?? '',
          photoUrl: firebaseUser.photoURL,
          roles: [], // Empty roles - needs role selection
        );

        await _userRepository.createOrUpdateUser(newUser);
        emit(NeedRoleSelection(newUser));
        return;
      }

      // Get user from Firestore
      final appUser = await _userRepository.getUserByUid(firebaseUser.uid);

      if (appUser == null) {
        emit(AuthError('User data not found'));
        return;
      }

      // Check if user has roles
      if (appUser.roles.isEmpty) {
        emit(NeedRoleSelection(appUser));
      } else {
        emit(Authenticated(appUser));
      }
    } catch (e) {
      emit(AuthError('Failed to check auth status: ${e.toString()}'));
    }
  }

  // Sign in with Google
  Future<void> _onSignInWithGoogle(
      SignInWithGoogleRequested event,
      Emitter<AuthState> emit,
      ) async {
    // emit(AuthLoading());

    try {
      final userCredential = await _authService.signInWithGoogle();
      print(userCredential);

      if (userCredential == null) {
        emit(Unauthenticated());
        return;
      }

      final firebaseUser = userCredential.user!;
      print("hihihihi");

      // Check if user exists in Firestore
      final userExists = await _userRepository.userExists(firebaseUser.uid);
      print(userExists);

      if (!userExists) {
        // Create new user
        final newUser = AppUser.fromFirebaseUser(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'User',
          email: firebaseUser.email ?? '',
          photoUrl: firebaseUser.photoURL,
          roles: [], // Empty roles - needs selection
        );

        await _userRepository.createOrUpdateUser(newUser);
        print("hihihihs5252");
        emit(NeedRoleSelection(newUser));
      } else {
        // Get existing user
        final appUser = await _userRepository.getUserByUid(firebaseUser.uid);
        print("hgcfvdbhcgxv");

        if (appUser == null) {
          emit(AuthError('User data not found'));
          return;
        }

        if (appUser.roles.isEmpty) {
          emit(NeedRoleSelection(appUser));
        } else {
          emit(Authenticated(appUser));
        }
      }
    } catch (e) {
      emit(AuthError('Sign in failed: ${e.toString()}'));
    }
  }

  // Sign out
  Future<void> _onSignOut(
      SignOutRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    try {
      await _authService.signOut();
      emit(Unauthenticated());
    } catch (e) {
      emit(AuthError('Sign out failed: ${e.toString()}'));
    }
  }

  // Update user roles
  Future<void> _onUpdateUserRoles(
      UpdateUserRoles event,
      Emitter<AuthState> emit,
      ) async {
    if (state is! NeedRoleSelection) return;

    final currentUser = (state as NeedRoleSelection).user;
    emit(AuthLoading());

    try {
      await _userRepository.updateUserRoles(currentUser.uid, event.roles);

      final updatedUser = currentUser.copyWith(roles: event.roles);
      emit(Authenticated(updatedUser));
    } catch (e) {
      emit(AuthError('Failed to update roles: ${e.toString()}'));
      emit(NeedRoleSelection(currentUser));
    }
  }
}