// lib/services/api_config.dart
import 'auth_service.dart';

class ApiConfig {
  static const String baseUrl = "http://196.189.188.231:7002";

  // Material endpoints
  static String getMaterials() => "$baseUrl/api/Material";
  static String getMaterialById(String id) => "$baseUrl/api/Material/$id";
  static String updateMaterial(String id) => "$baseUrl/api/Material/$id";
  static String deleteMaterial(String id) => "$baseUrl/api/Material/$id";
  static String softDeleteMaterial(String id) => "$baseUrl/api/Material/soft/$id";
  static String getMaterialsByType(String type) => "$baseUrl/api/Material/bytype/$type";
  static String calculateWeightedAverage(String id) => "$baseUrl/api/Material/calculate-weighted-average/$id";

  // Updated headers method to dynamically get token
  static Future<Map<String, String>> getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
}