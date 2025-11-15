abstract class ProfileEvent {}

// Load profile
class LoadProfile extends ProfileEvent {
  final String userId;

  LoadProfile(this.userId);
}

// Update name
class UpdateProfileName extends ProfileEvent {
  final String name;

  UpdateProfileName(this.name);
}

// Update roles
class UpdateProfileRoles extends ProfileEvent {
  final List<String> roles;

  UpdateProfileRoles(this.roles);
}

// Logout
class LogoutRequested extends ProfileEvent {}