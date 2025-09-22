// lib/models/login_response.dart

class LoginResponse {
  final bool? succeeded;
  final String? message;
  final LoginData? data;

  LoginResponse({this.succeeded, this.message, this.data});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      succeeded: json['succeeded'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'succeeded': succeeded,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class LoginData {
  final String? token;
  final String? userID;
  final String? fullName;
  final String? email;
  final String? role;
  final bool? isOwner;
  final bool? isSuperAdmin;
  final String? companyID;
  final String? companyName;

  LoginData({
    this.token,
    this.userID,
    this.fullName,
    this.email,
    this.role,
    this.isOwner,
    this.isSuperAdmin,
    this.companyID,
    this.companyName,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      token: json['token'] as String?,
      userID: json['userID'] as String?,
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      role: json['role'] as String?,
      isOwner: json['isOwner'] as bool?,
      isSuperAdmin: json['isSuperAdmin'] as bool?,
      companyID: json['companyID']?.toString(),
      companyName: json['companyName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'userID': userID,
      'fullName': fullName,
      'email': email,
      'role': role,
      'isOwner': isOwner,
      'isSuperAdmin': isSuperAdmin,
      'companyID': companyID,
      'companyName': companyName,
    };
  }
}