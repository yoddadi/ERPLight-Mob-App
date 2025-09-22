class Employee {
  final String employeeID;
  final String companyID;
  final String companyName;
  final String firstName;
  final String middleName;
  final String lastName;
  final String fullName;
  final bool hasNationalIDPhoto;
  final DateTime dateOfBirth;
  final String gender;
  final String maritalStatus;
  final String emailAddress;
  final String phoneNumber;
  final String address;
  final String jobTitle;
  final String departmentID;
  final String managerID;
  final String managerName;
  final DateTime hireDate;
  final DateTime? terminationDate;
  final String employmentStatus;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String yearsOfEducation;
  final String userID;
  final DateTime createdDate;
  final DateTime updatedDate;

  Employee({
    required this.employeeID,
    required this.companyID,
    required this.companyName,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.fullName,
    required this.hasNationalIDPhoto,
    required this.dateOfBirth,
    required this.gender,
    required this.maritalStatus,
    required this.emailAddress,
    required this.phoneNumber,
    required this.address,
    required this.jobTitle,
    required this.departmentID,
    required this.managerID,
    required this.managerName,
    required this.hireDate,
    this.terminationDate,
    required this.employmentStatus,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.yearsOfEducation,
    required this.userID,
    required this.createdDate,
    required this.updatedDate,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      employeeID: json['employeeID'] ?? '',
      companyID: json['companyID'] ?? '',
      companyName: json['companyName'] ?? '',
      firstName: json['firstName'] ?? '',
      middleName: json['middleName'] ?? '',
      lastName: json['lastName'] ?? '',
      fullName: json['fullName'] ?? '',
      hasNationalIDPhoto: json['hasNationalIDPhoto'] ?? false,
      dateOfBirth: DateTime.parse(json['dateOfBirth'] ?? DateTime.now().toString()),
      gender: json['gender'] ?? '',
      maritalStatus: json['maritalStatus'] ?? '',
      emailAddress: json['emailAddress'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      address: json['address'] ?? '',
      jobTitle: json['jobTitle'] ?? '',
      departmentID: json['departmentID'] ?? '',
      managerID: json['managerID'] ?? '',
      managerName: json['managerName'] ?? '',
      hireDate: DateTime.parse(json['hireDate'] ?? DateTime.now().toString()),
      terminationDate: json['terminationDate'] != null ? DateTime.parse(json['terminationDate']) : null,
      employmentStatus: json['employmentStatus'] ?? '',
      emergencyContactName: json['emergencyContactName'] ?? '',
      emergencyContactPhone: json['emergencyContactPhone'] ?? '',
      yearsOfEducation: json['yearsOfEducation'] ?? '',
      userID: json['userID'] ?? '',
      createdDate: DateTime.parse(json['createdDate'] ?? DateTime.now().toString()),
      updatedDate: DateTime.parse(json['updatedDate'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeID': employeeID,
      'companyID': companyID,
      'companyName': companyName,
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'fullName': fullName,
      'hasNationalIDPhoto': hasNationalIDPhoto,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'maritalStatus': maritalStatus,
      'emailAddress': emailAddress,
      'phoneNumber': phoneNumber,
      'address': address,
      'jobTitle': jobTitle,
      'departmentID': departmentID,
      'managerID': managerID,
      'managerName': managerName,
      'hireDate': hireDate.toIso8601String(),
      'terminationDate': terminationDate?.toIso8601String(),
      'employmentStatus': employmentStatus,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'yearsOfEducation': yearsOfEducation,
      'userID': userID,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate.toIso8601String(),
    };
  }
}