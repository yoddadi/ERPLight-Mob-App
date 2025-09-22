class DisbursementTransaction {
  final String id;
  final String companyID;
  final String companyName;
  final String voucherNo;
  final DateTime voucherDate;
  final double amount; // convert int/float into double
  final int beneficiaryType;
  final String beneficiaryName;
  final String method;
  final String methodRemark;
  final int currentStatus;
  final DateTime createdDate;
  final DateTime updatedDate;
  final bool state;

  DisbursementTransaction({
    required this.id,
    required this.companyID,
    required this.companyName,
    required this.voucherNo,
    required this.voucherDate,
    required this.amount,
    required this.beneficiaryType,
    required this.beneficiaryName,
    required this.method,
    required this.methodRemark,
    required this.currentStatus,
    required this.createdDate,
    required this.updatedDate,
    required this.state,
  });

  factory DisbursementTransaction.fromJson(Map<String, dynamic> json) {
    return DisbursementTransaction(
      id: json['id']?.toString() ?? '',
      companyID: json['companyID']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? '',
      voucherNo: json['voucherNo']?.toString() ?? '',
      voucherDate: DateTime.tryParse(json['voucherDate']?.toString() ?? '') ??
          DateTime.now(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      beneficiaryType: json['beneficiaryType'] is int
          ? json['beneficiaryType']
          : int.tryParse(json['beneficiaryType']?.toString() ?? '') ?? 0,
      beneficiaryName: json['beneficiaryName']?.toString() ?? '',
      method: json['method']?.toString() ?? '',
      methodRemark: json['methodRemark']?.toString() ?? '',
      currentStatus: json['currentStatus'] is int
          ? json['currentStatus']
          : int.tryParse(json['currentStatus']?.toString() ?? '') ?? 0,
      createdDate: DateTime.tryParse(json['createdDate']?.toString() ?? '') ??
          DateTime.now(),
      updatedDate: DateTime.tryParse(json['updatedDate']?.toString() ?? '') ??
          DateTime.now(),
      state: json['state'] is bool
          ? json['state']
          : (json['state']?.toString().toLowerCase() == 'true'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'companyID': companyID,
      'companyName': companyName,
      'voucherNo': voucherNo,
      'voucherDate': voucherDate.toIso8601String(),
      'amount': amount,
      'beneficiaryType': beneficiaryType,
      'beneficiaryName': beneficiaryName,
      'method': method,
      'methodRemark': methodRemark,
      'currentStatus': currentStatus,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate.toIso8601String(),
      'state': state,
    };
  }
}
