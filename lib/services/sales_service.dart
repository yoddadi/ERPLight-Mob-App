import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sales_voucher.dart';

class PaginatedSalesResult {
  final List<SalesVoucher> vouchers;
  final int totalRecords;

  PaginatedSalesResult({
    required this.vouchers,
    required this.totalRecords,
  });
}

class SalesService {
  static const String baseUrl = 'http://196.189.188.231:7004';

  /// Get sales vouchers (paginated)
  Future<PaginatedSalesResult> getSalesVouchers(
      String token, {
        int pageNumber = 1,
        int pageSize = 20,
        String? voucherNo,
        DateTime? fromDate,
        DateTime? toDate,
        String? customerId,
        String? finishedGoodId,
        int? salesType,
        int? status,
      }) async {
    final Map<String, String> queryParams = {
      'pageNumber': pageNumber.toString(),
      'pageSize': pageSize.toString(),
    };

    if (voucherNo != null && voucherNo.isNotEmpty) queryParams['voucherNo'] = voucherNo;
    if (fromDate != null) queryParams['fromDate'] = fromDate.toUtc().toIso8601String();
    if (toDate != null) queryParams['toDate'] = toDate.toUtc().toIso8601String();
    if (customerId != null && customerId.isNotEmpty) queryParams['customerId'] = customerId;
    if (finishedGoodId != null && finishedGoodId.isNotEmpty) queryParams['finishedGoodId'] = finishedGoodId;
    if (salesType != null) queryParams['salesType'] = salesType.toString();
    if (status != null) queryParams['status'] = status.toString();

    final uri = Uri.parse('$baseUrl/api/StockOutVoucher/paginated').replace(queryParameters: queryParams);

    final headers = {
      'Authorization': 'Bearer $token',
      'accept': 'application/json',
      'Content-Type': 'application/json',
    };

    final response = await http.get(uri, headers: headers);

    print('GET $uri');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> items = decoded['data']?['data'] ?? [];
      final int totalRecords = decoded['data']?['totalRecords'] ?? 0;

      final vouchers = items.map<SalesVoucher>((e) {
        if (e is Map<String, dynamic>) return SalesVoucher.fromJson(e);
        if (e is Map) return SalesVoucher.fromJson(Map<String, dynamic>.from(e));
        throw Exception('Unexpected item type: ${e.runtimeType}');
      }).toList();

      print('Number of vouchers on this page: ${vouchers.length}');
      print('Total vouchers in database: $totalRecords');

      return PaginatedSalesResult(vouchers: vouchers, totalRecords: totalRecords);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized (401) - check token');
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }

  /// Create a new sales voucher
  Future<SalesVoucher> createSalesVoucher(String token, Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/api/Sales');
    final res = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: json.encode(data),
    );

    print('POST $url -> ${res.statusCode}');
    print('Body: ${res.body}');

    if (res.statusCode == 200) {
      return SalesVoucher.fromJson(json.decode(res.body));
    } else if (res.statusCode == 401) {
      throw Exception('Unauthorized (401)');
    } else {
      throw Exception('Failed to create: HTTP ${res.statusCode}');
    }
  }

  /// Update existing sales voucher
  Future<SalesVoucher> updateSalesVoucher(String token, String id, Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/api/Sales/$id');
    final res = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: json.encode(data),
    );

    print('PUT $url -> ${res.statusCode}');
    print('Body: ${res.body}');

    if (res.statusCode == 200) {
      return SalesVoucher.fromJson(json.decode(res.body));
    } else if (res.statusCode == 401) {
      throw Exception('Unauthorized (401)');
    } else {
      throw Exception('Failed to update: HTTP ${res.statusCode}');
    }
  }

  /// Delete a sales voucher
  Future<void> deleteSalesVoucher(String token, String id) async {
    final url = Uri.parse('$baseUrl/api/Sales/$id');
    final res = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'accept': 'application/json',
      },
    );

    print('DELETE $url -> ${res.statusCode}');
    print('Body: ${res.body}');

    if (res.statusCode != 200) {
      if (res.statusCode == 401) throw Exception('Unauthorized (401)');
      throw Exception('Failed to delete: HTTP ${res.statusCode}');
    }
  }

  /// Update voucher status
  Future<SalesVoucher> updateSalesStatus(String token, String id, String userId, int status) async {
    final url = Uri.parse('$baseUrl/api/Sales/status');
    final res = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: json.encode({
        'id': id,
        'userId': userId,
        'status': status,
      }),
    );

    print('PUT $url -> ${res.statusCode}');
    print('Body: ${res.body}');

    if (res.statusCode == 200) {
      return SalesVoucher.fromJson(json.decode(res.body));
    } else if (res.statusCode == 401) {
      throw Exception('Unauthorized (401)');
    } else {
      throw Exception('Failed to update status: HTTP ${res.statusCode}');
    }
  }
}
