class StockReceivingVoucherModel {
  final String? id;
  final String? voucherNumber;
  final String? supplierName;
  final DateTime? receivedDate;
  final String? companyID;
  final List<StockReceivingVoucherItem>? items;

  StockReceivingVoucherModel({
    this.id,
    this.voucherNumber,
    this.supplierName,
    this.receivedDate,
    this.companyID,
    this.items,
  });

  factory StockReceivingVoucherModel.fromJson(Map<String, dynamic> json) {
    return StockReceivingVoucherModel(
      id: json['id']?.toString(),
      voucherNumber: json['voucherNumber']?.toString(),
      supplierName: json['supplierName']?.toString(),
      companyID: json['companyID']?.toString(),
      receivedDate: json['receivedDate'] != null
          ? DateTime.tryParse(json['receivedDate'].toString())?.toUtc()
          : null,
      items: json['items'] != null
          ? (json['items'] as List)
          .map((e) => StockReceivingVoucherItem.fromJson(e))
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'voucherNumber': voucherNumber,
      'supplierName': supplierName,
      'companyID': companyID,
      'receivedDate': receivedDate?.toIso8601String(),
      'items': items?.map((e) => e.toJson()).toList(),
    };
  }
}

class StockReceivingVoucherItem {
  final String? id;
  final String? materialName;
  final double? quantity;
  final String? unit;

  StockReceivingVoucherItem({
    this.id,
    this.materialName,
    this.quantity,
    this.unit,
  });

  factory StockReceivingVoucherItem.fromJson(Map<String, dynamic> json) {
    return StockReceivingVoucherItem(
      id: json['id']?.toString(),
      materialName: json['materialName']?.toString(),
      quantity: (json['quantity'] != null)
          ? double.tryParse(json['quantity'].toString())
          : null,
      unit: json['unit']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'materialName': materialName,
      'quantity': quantity,
      'unit': unit,
    };
  }
}
