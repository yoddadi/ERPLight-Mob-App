import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/disbursement_transaction.dart';

class DisbursementService {
  final String baseUrl = "http://196.189.188.231:7004/api";

  Future<List<DisbursementTransaction>> fetchDisbursements(String token, String companyId) async {
    final url = Uri.parse("$baseUrl/DisbursementTransaction");

    final response = await http.get(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
        "companyId": companyId,
      },
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic> && decoded.containsKey("data")) {
        return (decoded["data"] as List)
            .map((e) => DisbursementTransaction.fromJson(e))
            .toList();
      }

      if (decoded is List) {
        return decoded.map((e) => DisbursementTransaction.fromJson(e)).toList();
      }

      throw Exception("Unexpected response format: $decoded");
    } else {
      throw Exception("Failed to load disbursements: ${response.statusCode}");
    }
  }
}
