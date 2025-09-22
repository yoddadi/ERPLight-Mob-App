import 'package:uuid/uuid.dart';
class VoucherDetailItem {
  String materialId;
  String materialName;
  String materialCode;
  int quantity;
  double unitCost;
  int vat;
  int wth;

  VoucherDetailItem({
    required this.materialId,
    required this.materialName,
    required this.materialCode,
    required this.quantity,
    required this.unitCost,
    required this.vat,
    required this.wth,
  });

  Map<String, dynamic> toJson(String voucherId, String supplierName) {
    return {
      'id': Uuid().v4(),
      'stockReceivingVoucherID': voucherId,
      'material_Id': materialId, // ⚠️ Must be "material_Id" with underscore
      'materialName': materialName,
      'materialCode': materialCode,
      'quantity': quantity,
      'unitCost': unitCost,
      'subTotalCost': quantity * unitCost,
      'vat': vat,
      'wth': wth,
      'createdDate': DateTime.now().toIso8601String(),
      'updatedDate': null,
      'state': true,
      'voucherNo': 'GRNKA${voucherId.substring(voucherId.length - 4)}/25',
      'supplierName': supplierName,
      'totalCost': quantity * unitCost,
      'currentStatus': 0,
    };
  }
}