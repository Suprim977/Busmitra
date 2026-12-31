enum UserRole { passenger, driver, admin }

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
    role: UserRole.values.byName(json['role'] as String),
    phone: json['phone'] as String?,
  );

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String? phone;
}
