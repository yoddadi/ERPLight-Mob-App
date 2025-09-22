import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/user.dart';
import '../models/material.dart';
import '../models/dashboard_report.dart';
import '../utils/date_formatter.dart';
import '../models/stock_receiving_voucher.dart';
import '../pages/collection_transaction_page.dart';
import 'dart:async';

// DateTime Utility Class
class DateTimeUtils {
  static DateTime parseToUtc(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);

      // If it's already UTC, return as is
      if (dateTime.isUtc) return dateTime;

      // If it has timezone offset (contains + or -), parse accordingly
      if (dateString.contains('+') || dateString.contains('-')) {
        // Parse with timezone offset and convert to UTC
        return dateTime.toUtc();
      }

      // If no timezone info, assume it's local and convert to UTC
      return DateTime.utc(
        dateTime.year,
        dateTime.month,
        dateTime.day,
        dateTime.hour,
        dateTime.minute,
        dateTime.second,
        dateTime.millisecond,
        dateTime.microsecond,
      );
    } catch (e) {
      print('Error parsing date: $dateString, error: $e');
      return DateTime.now().toUtc();
    }
  }

  static dynamic convertJsonDates(dynamic data) {
    if (data is Map<String, dynamic>) {
      return _convertMapDates(data);
    } else if (data is List) {
      return _convertListDates(data);
    } else if (data is String && _isDateString(data)) {
      return parseToUtc(data).toIso8601String();
    }
    return data;
  }

  static Map<String, dynamic> _convertMapDates(Map<String, dynamic> json) {
    final converted = <String, dynamic>{};

    json.forEach((key, value) {
      if (value is String && _isDateString(value)) {
        converted[key] = parseToUtc(value).toIso8601String();
      } else if (value is Map<String, dynamic>) {
        converted[key] = _convertMapDates(value);
      } else if (value is List) {
        converted[key] = _convertListDates(value);
      } else {
        converted[key] = value;
      }
    });

    return converted;
  }

  static List _convertListDates(List list) {
    return list.map((item) {
      if (item is Map<String, dynamic>) {
        return _convertMapDates(item);
      } else if (item is List) {
        return _convertListDates(item);
      } else if (item is String && _isDateString(item)) {
        return parseToUtc(item).toIso8601String();
      }
      return item;
    }).toList();
  }

  static bool _isDateString(String value) {
    // Simple pattern matching for common date formats
    return RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(value) ||
        value.contains('T') && RegExp(r'\d{2}:\d{2}:\d{2}').hasMatch(value);
  }
}

class ApiService {
  static const String baseUrl = 'http://196.189.188.231:7004'; // CHANGED FROM 7002 TO 7004

  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  ApiService._internal();

  String? _token;

  // ---- Helpers ----
  Uri _u(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers({bool withAuth = true, bool isJson = true}) {
    final h = <String, String>{
      'Accept': 'application/json',
    };

    if (isJson) {
      h['Content-Type'] = 'application/json';
    }

    if (withAuth && (_token != null && _token!.isNotEmpty)) {
      h['Authorization'] = 'Bearer $_token';
    }
    return h;
  }

  String _prettyFail(String op, http.Response res) {
    return '$op failed: ${res.statusCode} ${res.body}';
  }

  // Enhanced HTTP methods with date conversion
  Future<http.Response> _get(String endpoint) async {
    final response = await http.get(
      _u(endpoint),
      headers: _headers(),
    ).timeout(const Duration(seconds: 20));

    return _convertResponseDates(response);
  }

  Future<http.Response> _post(String endpoint,
      {dynamic body, bool isJson = true}) async {
    final response = await http.post(
      _u(endpoint),
      headers: _headers(isJson: isJson),
      body: body != null ? (isJson ? json.encode(body) : body) : null,
    ).timeout(const Duration(seconds: 20));

    return _convertResponseDates(response);
  }

  Future<http.Response> _put(String endpoint,
      {dynamic body, bool isJson = true}) async {
    final response = await http.put(
      _u(endpoint),
      headers: _headers(isJson: isJson),
      body: body != null ? (isJson ? json.encode(body) : body) : null,
    ).timeout(const Duration(seconds: 20));

    return _convertResponseDates(response);
  }

  Future<http.Response> _delete(String endpoint) async {
    final response = await http.delete(
      _u(endpoint),
      headers: _headers(),
    ).timeout(const Duration(seconds: 15));

    return _convertResponseDates(response);
  }

  Future<http.Response> _convertResponseDates(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final dynamic jsonResponse = json.decode(response.body);
        final convertedJson = DateTimeUtils.convertJsonDates(jsonResponse);

        return http.Response(
          json.encode(convertedJson),
          response.statusCode,
          headers: response.headers,
          request: response.request,
          isRedirect: response.isRedirect,
          persistentConnection: response.persistentConnection,
          reasonPhrase: response.reasonPhrase,
        );
      } catch (e) {
        print('Date conversion error: $e');
        // Return original response if conversion fails
        return response;
      }
    }
    return response;
  }

  // ---- Token / Session ----
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  Future<void> _saveLogin(LoginResponse resp) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', resp.data?.token ?? '');
    await prefs.setString('userID', resp.data?.userID ?? '');
    await prefs.setString('fullName', resp.data?.fullName ?? '');
    await prefs.setString('email', resp.data?.email ?? '');
    await prefs.setString('role', resp.data?.role ?? '');
    await prefs.setBool('isOwner', resp.data?.isOwner ?? false);
    await prefs.setBool('isSuperAdmin', resp.data?.isSuperAdmin ?? false);
    await prefs.setString('companyID', resp.data?.companyID ?? '');
    await prefs.setString('companyName', resp.data?.companyName ?? '');
    _token = resp.data?.token;
  }

  // ---- AUTH ----
  Future<LoginResponse> login(String email, String password) async {
    final requestBody = {
      "email": email,
      "password": password,
    };

    final res = await http.post(
      _u('/api/User/login'),
      headers: _headers(withAuth: false, isJson: true),
      body: json.encode(requestBody),
    ).timeout(const Duration(seconds: 20));

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final convertedRes = await _convertResponseDates(res);
      final data = LoginResponse.fromJson(
          jsonDecode(convertedRes.body) as Map<String, dynamic>);
      await _saveLogin(data);
      return data;
    } else {
      throw Exception(_prettyFail('Login', res));
    }
  }

  Future<void> logout() async {
    try {
      await _post('/api/User/logout');
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      _token = null;
    }
  }

  // ---- DASHBOARD ----
  Future<Map<String, dynamic>> getDashboardReport(String token, String companyId, DateTime fromDate, DateTime toDate, {int limit = 10}) async {
    try {
      // Format dates to ISO string
      final fromDateStr = fromDate.toIso8601String();
      final toDateStr = toDate.toIso8601String();

      // Use the correct endpoint from the API documentation
      final url = 'http://196.189.188.231:7004/api/DashboardReport?'
          'CompanyId=$companyId'
          '&FromDate=$fromDateStr'
          '&ToDate=$toDateStr'
          '&Limit=$limit';

      print('=== API CALL DEBUG ===');
      print('URL: $url');
      print('Company ID: $companyId');
      print('Date Range: $fromDateStr to $toDateStr');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('API Success: Dashboard report data received');
        return data;
      } else {
        print('API Error ${response.statusCode}: ${response.body}');
        throw Exception('Server returned ${response.statusCode}');
      }
    } catch (e) {
      print('API Exception: $e');
      throw Exception('Failed to load dashboard report: $e');
    }
  }

  // ---- USERS ----
  Future<List<UserModel>> getUsers([String? companyID]) async {
    final res = await _get('/api/User');

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);
      List<UserModel> users = [];

      if (raw is List) {
        users = raw.map<UserModel>((e) => UserModel.fromJson(e)).toList();
      } else if (raw is Map && raw['data'] is List) {
        users = (raw['data'] as List)
            .map<UserModel>((e) => UserModel.fromJson(e))
            .toList();
      } else if (raw is Map<String, dynamic>) {
        users = [UserModel.fromJson(raw)];
      }

      if (companyID != null && companyID.isNotEmpty) {
        users = users.where((u) => u.companyID == companyID).toList();
      }
      return users;
    } else if (res.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else {
      throw Exception(_prettyFail('Load users', res));
    }
  }

  Future<UserModel> addUser(Map<String, dynamic> data) async {
    // ✅ CORRECT FORMAT: Wrap in "userDto" and convert role to int
    final requestBody = {
      "userDto": {
        "fullName": data["fullName"],
        "email": data["email"],
        "password": data["password"],
        "role": _convertRoleToInt(data["role"]), // Convert string role to int
        "companyID": data["companyID"],
      }
    };

    final res = await _post('/api/User', body: requestBody);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);
      if (raw is Map<String, dynamic>) {
        if (raw.containsKey('data')) {
          return UserModel.fromJson(raw['data']);
        }
        return UserModel.fromJson(raw);
      }
      throw Exception('Unexpected response while adding user.');
    } else {
      throw Exception('Add user failed: ${res.statusCode} - ${res.body}');
    }
  }

  // Helper method to convert role string to int
  int _convertRoleToInt(String? role) {
    final roles = {
      "Owner": 0,
      "Admin": 1,
      "Manager": 2,
      "Cashier": 3,
      "Sales": 4,
      "StoreKeeper": 5,
    };
    return roles[role] ?? 0; // Default to Owner (0) if not found
  }

  Future<bool> deleteUser(String userId) async {
    try {
      // First try soft delete
      final softResponse = await _delete('/api/User/soft/$userId');
      if (softResponse.statusCode >= 200 && softResponse.statusCode < 300) {
        return true;
      }

      // If soft delete fails, try hard delete
      final hardResponse = await _delete('/api/User/$userId');
      return hardResponse.statusCode >= 200 && hardResponse.statusCode < 300;
    } catch (e) {
      print('Delete user error: $e');
      return false;
    }
  }

  // ---- MATERIALS ----
  Future<List<MaterialModel>> getMaterials() async {
    final res = await _get('/api/Material');

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);
      List<MaterialModel> materials = [];

      if (raw is List) {
        materials =
            raw.map<MaterialModel>((e) => MaterialModel.fromJson(e)).toList();
      } else if (raw is Map && raw['data'] is List) {
        materials = (raw['data'] as List)
            .map<MaterialModel>((e) => MaterialModel.fromJson(e))
            .toList();
      } else if (raw is Map<String, dynamic>) {
        materials = [MaterialModel.fromJson(raw)];
      }

      return materials;
    } else if (res.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else {
      throw Exception(_prettyFail('Load materials', res));
    }
  }

  Future<MaterialModel> addMaterial(Map<String, dynamic> data) async {
    final res = await _post('/api/Material', body: data);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);
      if (raw is Map<String, dynamic>) {
        if (raw.containsKey('data')) {
          return MaterialModel.fromJson(raw['data']);
        }
        return MaterialModel.fromJson(raw);
      }
      throw Exception('Unexpected response while adding material.');
    } else {
      throw Exception(_prettyFail('Add material', res));
    }
  }

  Future<MaterialModel> updateMaterial(String materialId,
      Map<String, dynamic> data) async {
    final res = await _put('/api/Material/$materialId', body: data);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);
      if (raw is Map<String, dynamic>) {
        if (raw.containsKey('data')) {
          return MaterialModel.fromJson(raw['data']);
        }
        return MaterialModel.fromJson(raw);
      }
      throw Exception('Unexpected response while updating material.');
    } else {
      throw Exception(_prettyFail('Update material', res));
    }
  }

  Future<bool> deleteMaterial(String materialId) async {
    final res = await _delete('/api/Material/$materialId');
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  // ---- STOCK RECEIVING VOUCHERS ----
  Future<List<StockReceivingVoucherModel>> getStockReceivingVouchers() async {
    final res = await _get('/api/StockReceivingVoucher');

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);

      if (raw is List) {
        return raw.map<StockReceivingVoucherModel>(
              (e) => StockReceivingVoucherModel.fromJson(e),
        ).toList();
      } else if (raw is Map && raw['data'] is List) {
        return (raw['data'] as List)
            .map<StockReceivingVoucherModel>(
                (e) => StockReceivingVoucherModel.fromJson(e))
            .toList();
      }
      return [];
    } else {
      throw Exception(_prettyFail('Load stock receiving vouchers', res));
    }
  }

  Future<StockReceivingVoucherModel> getStockReceivingVoucherDetails(
      String id) async {
    final res = await _get('/api/StockReceivingVoucher/$id');

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);
      return StockReceivingVoucherModel.fromJson(raw);
    } else {
      throw Exception(_prettyFail('Load stock receiving voucher details', res));
    }
  }

  Future<List<StockReceivingVoucherModel>> searchStockReceivingVouchers(
      String query) async {
    final res = await _get('/api/StockReceivingVoucher/search?query=$query');

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);

      if (raw is List) {
        return raw.map<StockReceivingVoucherModel>(
              (e) => StockReceivingVoucherModel.fromJson(e),
        ).toList();
      } else if (raw is Map && raw['data'] is List) {
        return (raw['data'] as List)
            .map<StockReceivingVoucherModel>(
                (e) => StockReceivingVoucherModel.fromJson(e))
            .toList();
      }
      return [];
    } else {
      throw Exception(_prettyFail('Search stock receiving vouchers', res));
    }
  }

  // ✅ NEW: CREATE STOCK RECEIVING VOUCHER (FIXES THE ERROR)
  Future<StockReceivingVoucherModel> createStockReceivingVoucher(
      StockReceivingVoucherModel voucher) async {
    // Convert model to JSON before sending to avoid the error
    final res = await _post(
        '/api/StockReceivingVoucher', body: voucher.toJson());

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);
      return StockReceivingVoucherModel.fromJson(raw);
    } else {
      throw Exception(_prettyFail('Create stock receiving voucher', res));
    }
  }

  // ✅ NEW: UPDATE STOCK RECEIVING VOUCHER (FIXES THE ERROR)
  Future<StockReceivingVoucherModel> updateStockReceivingVoucher(
      StockReceivingVoucherModel voucher) async {
    // Convert model to JSON before sending to avoid the error
    final res = await _put(
        '/api/StockReceivingVoucher/${voucher.id}', body: voucher.toJson());

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final raw = jsonDecode(res.body);
      return StockReceivingVoucherModel.fromJson(raw);
    } else {
      throw Exception(_prettyFail('Update stock receiving voucher', res));
    }
  }

  // ✅ NEW: DELETE STOCK RECEIVING VOUCHER
  Future<bool> deleteStockReceivingVoucher(String id) async {
    final res = await _delete('/api/StockReceivingVoucher/$id');
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  Future<List<dynamic>> getCollectionTransactions(String token,
      String companyId) async {
    final url = Uri.parse(
        "http://196.189.188.231:7004/api/CollectionTransaction");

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

      // if API wraps response in an object with "data"
      if (decoded is Map<String, dynamic> && decoded.containsKey("data")) {
        return decoded["data"];
      }

      // if API directly returns a list
      if (decoded is List) {
        return decoded;
      }

      throw Exception("Unexpected response format: $decoded");
    } else {
      throw Exception("Failed to load transactions: ${response.statusCode}");
    }
  }
  // ✅ ADD THIS METHOD INSIDE ApiService CLASS
  Future<dynamic> postJson(String endpoint, dynamic data) async {
    final response = await _post(endpoint, body: data);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      throw Exception('POST $endpoint failed: ${response.statusCode}');
    }
  }
  Future<List<dynamic>> getCompanies() async {
    try {
      final res = await _get('/api/Company');
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final raw = jsonDecode(res.body);

        // Handle: { "data": [...] }
        if (raw is Map<String, dynamic> && raw.containsKey('data')) {
          final data = raw['data'];
          if (data is List) {
            return data;
          } else {
            print('Unexpected format inside "data": $data');
            return [];
          }
        }
        // Handle: [ ... ]
        else if (raw is List) {
          return raw;
        }
        // Unexpected format
        else {
          print('Unexpected company response format: $raw');
          return [];
        }
      } else {
        throw Exception('Failed to load companies: ${res.statusCode}');
      }
    } catch (e) {
      print('Error in getCompanies: $e');
      rethrow;
    }
  }

  Future<dynamic> getSuppliers(String token) async {
    try {
      final response = await http.get(
        Uri.parse('http://196.189.188.231:7004/api/Supplier'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Supplier API Status Code: ${response.statusCode}');
      print('Supplier API Response: ${response.body}');

      if (response.statusCode == 200) {
        final decodedResponse = json.decode(response.body);

        // Handle both formats: { "data": [...] } or [ ... ]
        if (decodedResponse is Map<String, dynamic> && decodedResponse.containsKey('data')) {
          return decodedResponse['data'] as List<dynamic>;
        } else if (decodedResponse is List) {
          return decodedResponse;
        } else {
          print('Unexpected response format: $decodedResponse');
          return [];
        }
      } else {
        throw Exception('Failed to load suppliers: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getSuppliers: $e');
      rethrow;
    }
  }
  // In your ApiService class
  Future<List<dynamic>> getAdditionalParties(String token) async {
    try {
      final response = await http.get(
        Uri.parse('http://196.189.188.231:7004/api/AdditionalParties'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // Handle different possible response formats
        if (responseData is List) {
          return responseData;
        } else if (responseData is Map) {
          // Check if the response contains a data property with the list
          if (responseData.containsKey('data') && responseData['data'] is List) {
            return responseData['data'];
          }
          // Check if the response contains a items property with the list
          else if (responseData.containsKey('items') && responseData['items'] is List) {
            return responseData['items'];
          }
          // Check if the response contains a results property with the list
          else if (responseData.containsKey('results') && responseData['results'] is List) {
            return responseData['results'];
          }
          // If it's a map but we can't find the list, return an empty list
          else {
            return [];
          }
        } else {
          return [];
        }
      } else {
        throw Exception('Failed to load additional parties: Status code ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      throw Exception('Failed to load additional parties: $e');
    }
  }
}