enum UserRole { owner, kasir, gudang }

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.owner:
        return 'Owner';
      case UserRole.kasir:
        return 'Kasir';
      case UserRole.gudang:
        return 'Staff Gudang';
    }
  }

  String get icon {
    switch (this) {
      case UserRole.owner:
        return '👑';
      case UserRole.kasir:
        return '🧾';
      case UserRole.gudang:
        return '📦';
    }
  }
}

class UserAccount {
  final String username;
  final String displayName;
  final String pin;
  final UserRole role;

  const UserAccount({
    required this.username,
    required this.displayName,
    required this.pin,
    required this.role,
  });
}
