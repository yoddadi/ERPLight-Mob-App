// lib/models/material.dart
class MaterialModel {
  final String id;
  final String name;
  final String code;
  final String type;
  final String mou;
  final int initialQty;
  final double unitCost;
  final int currentQty;
  final double wac;

  MaterialModel({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    required this.mou,
    required this.initialQty,
    required this.unitCost,
    required this.currentQty,
    required this.wac,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      mou: json['mou']?.toString() ?? '',
      initialQty: (json['initialQty'] ?? 0) as int,
      unitCost: (json['unitCost'] ?? 0.0).toDouble(),
      currentQty: (json['currentQty'] ?? 0) as int,
      wac: (json['wac'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'type': type,
      'mou': mou,
      'initialQty': initialQty,
      'unitCost': unitCost,
      'currentQty': currentQty,
      'wac': wac,
    };
  }
}