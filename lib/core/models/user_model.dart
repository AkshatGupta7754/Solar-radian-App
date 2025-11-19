// lib/core/models/user_model.dart
enum UserRole { super_admin, admin, employee, customer }

UserRole roleFromString(String roleString) {
  switch (roleString.toLowerCase()) {
    case 'super_admin':
      return UserRole.super_admin;
    case 'admin':
      return UserRole.admin;
    case 'employee':
      return UserRole.employee;
    case 'user': // Handle 'user' as 'customer' for backward compatibility
    case 'customer':
      return UserRole.customer;
    default:
      return UserRole.customer;
  }
}

String roleToString(UserRole role) {
  switch (role) {
    case UserRole.super_admin:
      return 'super_admin';
    case UserRole.admin:
      return 'admin';
    case UserRole.employee:
      return 'employee';
    case UserRole.customer:
      return 'customer';
  }
}

class UserModel {
  final String id;
  final String customId;
  final String name;
  final String email;
  final UserRole role;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.customId,
    required this.name,
    required this.email,
    required this.role,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      customId: json['custom_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: roleFromString(json['role']?.toString() ?? 'customer'),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'custom_id': customId,
    'name': name,
    'email': email,
    'role': roleToString(role),
  };
}
