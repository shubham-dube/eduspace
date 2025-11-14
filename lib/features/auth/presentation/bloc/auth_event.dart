part of 'auth_bloc.dart';

abstract class AuthEvent {}

// Sign in with Google
class SignInWithGoogleRequested extends AuthEvent {}

// Sign out
class SignOutRequested extends AuthEvent {}

// Check auth status
class AuthStatusChecked extends AuthEvent {}

// Update user roles
class UpdateUserRoles extends AuthEvent {
  final List<String> roles;

  UpdateUserRoles(this.roles);
}