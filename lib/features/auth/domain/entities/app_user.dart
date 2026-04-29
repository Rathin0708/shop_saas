enum UserRole { shopOwner, manager, staff }

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final List<String> permissions;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.permissions,
  });

  bool hasPermission(String permission) {
    return permissions.contains(permission);
  }
}
