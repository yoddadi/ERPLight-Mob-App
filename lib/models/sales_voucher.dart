// models/sales_voucher.dart
class SalesVoucher {
  final String salesID;
  final String companyID;
  final String companyName;
  final String fG_ID;
  final String finishedGoodName;
  final String finishedGoodCode;
  final double quantity;
  final int moU;
  final double unitPrice;
  final double totalPrice;
  final String customerId;
  final String customerName;
  final int salesType;
  final String voucherNo;
  final DateTime voucherDate;
  final String createdBy;
  final String creatorName;
  final String approvedBy;
  final String approverName;
  final String cancelledBy;
  final String cancellerName;
  final int currentStatus;
  final String documents;
  final DateTime? createdDate;
  final DateTime? updatedDate;
  final bool state;

  SalesVoucher({
    required this.salesID,
    required this.companyID,
    required this.companyName,
    required this.fG_ID,
    required this.finishedGoodName,
    required this.finishedGoodCode,
    required this.quantity,
    required this.moU,
    required this.unitPrice,
    required this.totalPrice,
    required this.customerId,
    required this.customerName,
    required this.salesType,
    required this.voucherNo,
    required this.voucherDate,
    required this.createdBy,
    required this.creatorName,
    required this.approvedBy,
    required this.approverName,
    required this.cancelledBy,
    required this.cancellerName,
    required this.currentStatus,
    required this.documents,
    required this.createdDate,
    required this.updatedDate,
    required this.state,
  });

  // -------- Helpers --------
  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    try {
      if (v is DateTime) return v;
      if (v is String && v.isNotEmpty) return DateTime.parse(v).toLocal();
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v).toLocal();
      return DateTime.now();
    } catch (_) {
      return DateTime.now();
    }
  }

  static double _parseDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  // -------- Factory --------
  factory SalesVoucher.fromJson(Map<String, dynamic> json) {
    String readString(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k) && json[k] != null) return json[k].toString();
      }
      return '';
    }

    dynamic readValue(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k) && json[k] != null) return json[k];
      }
      return null;
    }

    return SalesVoucher(
      salesID: readString(['salesID', 'salesId', 'id']),
      companyID: readString(['companyID', 'companyId']),
      companyName: readString(['companyName']),
      fG_ID: readString(['fG_ID', 'finishedGoodId', 'fGId']),
      finishedGoodName: readString(['finishedGoodName', 'finishedGood']),
      finishedGoodCode: readString(['finishedGoodCode']),
      quantity: _parseDouble(readValue(['quantity', 'qty'])),
      moU: _parseInt(readValue(['moU', 'moUId'])),
      unitPrice: _parseDouble(readValue(['unitPrice', 'price'])),
      totalPrice: _parseDouble(readValue(['totalPrice', 'total'])),
      customerId: readString(['customerId', 'customerID']),
      customerName: readString(['customerName']),
      salesType: _parseInt(readValue(['salesType'])),
      voucherNo: readString(['voucherNo', 'voucherNumber']),
      voucherDate: _parseDate(readValue(['voucherDate', 'createdDate'])),
      createdBy: readString(['createdBy']),
      creatorName: readString(['creatorName']),
      approvedBy: readString(['approvedBy']),
      approverName: readString(['approverName']),
      cancelledBy: readString(['cancelledBy']),
      cancellerName: readString(['cancellerName']),
      currentStatus: _parseInt(readValue(['currentStatus', 'status'])),
      documents: readString(['documents']),
      createdDate: json.containsKey('createdDate') ? _parseDate(json['createdDate']) : null,
      updatedDate: json.containsKey('updatedDate') ? _parseDate(json['updatedDate']) : null,
      state: (json.containsKey('state')
          ? (json['state'] == true ||
          json['state'].toString().toLowerCase() == 'true')
          : true),
    );
  }

  // -------- toJson --------
  Map<String, dynamic> toJson() {
    return {
      'salesID': salesID,
      'companyID': companyID,
      'companyName': companyName,
      'fG_ID': fG_ID,
      'finishedGoodName': finishedGoodName,
      'finishedGoodCode': finishedGoodCode,
      'quantity': quantity,
      'moU': moU,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'customerId': customerId,
      'customerName': customerName,
      'salesType': salesType,
      'voucherNo': voucherNo,
      'voucherDate': voucherDate.toUtc().toIso8601String(),
      'createdBy': createdBy,
      'creatorName': creatorName,
      'approvedBy': approvedBy,
      'approverName': approverName,
      'cancelledBy': cancelledBy,
      'cancellerName': cancellerName,
      'currentStatus': currentStatus,
      'documents': documents,
      'createdDate': createdDate?.toUtc().toIso8601String(),
      'updatedDate': updatedDate?.toUtc().toIso8601String(),
      'state': state,
    };
  }
}
