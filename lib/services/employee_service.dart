import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee_model.dart';

class EmployeeService {
  static const String baseUrl = 'http://196.189.188.231:7002';
  static const String employeeEndpoint = '/api/Employee';

  // Get all employees
  static Future<List<Employee>> getEmployees(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl$employeeEndpoint'),
      headers: {
        'accept': 'text/plain',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Employee.fromJson(json)).toList();
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized: Invalid token');
    } else {
      throw Exception('Failed to load employees: ${response.statusCode}');
    }
  }

  // Get employee by ID
  static Future<Employee> getEmployeeById(String token, String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl$employeeEndpoint/$id'),
      headers: {
        'accept': 'text/plain',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);
      return Employee.fromJson(data);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized: Invalid token');
    } else {
      throw Exception('Failed to load employee: ${response.statusCode}');
    }
  }

  // Add new employee
  static Future<Map<String, dynamic>> addEmployee(String token, Map<String, dynamic> employeeData) async {
    final response = await http.post(
      Uri.parse('$baseUrl$employeeEndpoint'),
      headers: {
        'accept': 'text/plain',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(employeeData),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized: Invalid token');
    } else {
      throw Exception('Failed to add employee: ${response.statusCode}');
    }
  }

  // Update employee
  static Future<void> updateEmployee(String token, String id, Map<String, dynamic> employeeData) async {
    final response = await http.put(
      Uri.parse('$baseUrl$employeeEndpoint/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(employeeData),
    );

    if (response.statusCode == 200) {
      return;
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized: Invalid token');
    } else {
      throw Exception('Failed to update employee: ${response.statusCode}');
    }
  }

  // Delete employee
  static Future<void> deleteEmployee(String token, String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$employeeEndpoint/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return;
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized: Invalid token');
    } else {
      throw Exception('Failed to delete employee: ${response.statusCode}');
    }
  }
}