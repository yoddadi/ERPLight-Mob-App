import 'sales_voucher.dart';

class SalesResponse {
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final int totalRecords;
  final bool hasPrevious;
  final bool hasNext;
  final List<SalesVoucher> data;

  SalesResponse({
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.totalRecords,
    required this.hasPrevious,
    required this.hasNext,
    required this.data,
  });

  factory SalesResponse.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List;
    List<SalesVoucher> vouchers = list.map((i) => SalesVoucher.fromJson(i)).toList();

    return SalesResponse(
      pageNumber: json['pageNumber'] ?? 0,
      pageSize: json['pageSize'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      totalRecords: json['totalRecords'] ?? 0,
      hasPrevious: json['hasPrevious'] ?? false,
      hasNext: json['hasNext'] ?? false,
      data: vouchers,
    );
  }
}