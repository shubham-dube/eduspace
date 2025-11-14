part of 'auth_bloc.dart';

abstract class AuthState {}

// Initial state
class AuthInitial extends AuthState {}

// Loading state
class AuthLoading extends AuthState {}

// Authenticated state (user is logged in)
class Authenticated extends AuthState {
  final AppUser user;

  Authenticated(this.user);
}

// Unauthenticated state (user is not logged in)
class Unauthenticated extends AuthState {}

// Need role selection (user logged in but no roles set)
class NeedRoleSelection extends AuthState {
  final AppUser user;

  NeedRoleSelection(this.user);
}

// Error state
class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}