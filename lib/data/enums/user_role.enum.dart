/// System user roles for Subsyra.
///
/// Subsyra has two primary user roles according to the architecture specification:
/// - [UserRole.admin]: Platform operators with full administrative privileges.
/// - [UserRole.customer]: Subscribers managing their own plans, subscriptions, and billing.
enum UserRole {
  admin('Admin'),
  customer('Customer');

  final String value;
  const UserRole(this.value);

  String get label => value;

  bool get isAdmin => this == UserRole.admin;
  bool get isCustomer => this == UserRole.customer;

  /// Parses a string into a [UserRole], defaulting to [UserRole.admin] if null or unknown.
  static UserRole fromString(String? role) {
    if (role == null) return UserRole.admin;
    final normalized = role.trim().toLowerCase();
    if (normalized == 'customer') return UserRole.customer;
    return UserRole.admin;
  }
}

