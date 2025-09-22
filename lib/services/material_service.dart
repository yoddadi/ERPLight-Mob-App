// lib/services/material_service.dart
import 'package:kaya_inventory_app/services/api_service.dart';
import 'package:kaya_inventory_app/models/material.dart';

class MaterialService {
  static final ApiService _apiService = ApiService();

  // Get all materials
  static Future<List<MaterialModel>> getMaterials() async {
    try {
      return await _apiService.getMaterials();
    } catch (e) {
      throw Exception('Failed to load materials: $e');
    }
  }

  // Create new material
  static Future<MaterialModel> createMaterial(MaterialModel material) async {
    try {
      return await _apiService.addMaterial(material.toJson());
    } catch (e) {
      throw Exception('Failed to create material: $e');
    }
  }

  // Update material
  static Future<MaterialModel> updateMaterial(MaterialModel material) async {
    try {
      return await _apiService.updateMaterial(material.id!, material.toJson());
    } catch (e) {
      throw Exception('Failed to update material: $e');
    }
  }

  // Delete material
  static Future<bool> deleteMaterial(String materialId) async {
    try {
      return await _apiService.deleteMaterial(materialId);
    } catch (e) {
      throw Exception('Failed to delete material: $e');
    }
  }
}