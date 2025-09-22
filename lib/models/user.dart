// lib/models/user.dart
class UserModel {
  final String? userID;
  final String? fullName;
  final String? email;
  final String? role;
  final String? status;
  final bool? isOwner;
  final bool? isSuperAdmin;
  final String? companyID;
  final String? companyName;
  final String? activatedBy;
  final String? createdDate;

  UserModel({
    this.userID,
    this.fullName,
    this.email,
    this.role,
    this.status,
    this.isOwner,
    this.isSuperAdmin,
    this.companyID,
    this.companyName,
    this.activatedBy,
    this.createdDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userID: json['userID']?.toString() ?? json['id']?.toString(),
      fullName: json['fullName']?.toString() ?? json['name']?.toString(),
      email: json['email']?.toString(),
      role: json['role']?.toString(),
      status: json['status']?.toString(),
      isOwner: _toBool(json['isOwner']),
      isSuperAdmin: _toBool(json['isSuperAdmin']),
      companyID: json['companyID']?.toString(),
      companyName: json['companyName']?.toString(),
      activatedBy: json['activatedBy']?.toString(),
      createdDate: json['createdDate']?.toString(),
    );
  }

  static bool? _toBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is String) return v.toLowerCase() == 'true';
    if (v is num) return v != 0;
    return null;
  }
}