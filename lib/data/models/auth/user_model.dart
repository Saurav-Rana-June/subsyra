import 'package:subsyra/data/enums/user_role.enum.dart';

/// User profile model returned from Subsyra Backend (/api/users/login and /api/users/me).
class UserModel {
  final int id;
  final String fullName;
  final String emailAddress;
  final String mobileNumber;
  final String? profilePicture;
  final String? address;
  final UserRole role;

  UserModel({
    required this.id,
    required this.fullName,
    required this.emailAddress,
    required this.mobileNumber,
    this.profilePicture,
    this.address,
    required this.role,
  });

  bool get isAdmin => role.isAdmin;
  bool get isCustomer => role.isCustomer;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int? ?? 0,
      fullName: json['full_name'] as String? ?? '',
      emailAddress: json['email_address'] as String? ?? '',
      mobileNumber: json['mobile_number'] as String? ?? '',
      profilePicture: json['profile_picture'] as String?,
      address: json['address'] as String?,
      role: UserRole.fromString(json['role'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email_address': emailAddress,
      'mobile_number': mobileNumber,
      'profile_picture': profilePicture,
      'address': address,
      'role': role.value.toUpperCase(),
    };
  }
}
