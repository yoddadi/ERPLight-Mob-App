// lib/pages/edit_material_dialog.dart
import 'package:flutter/material.dart';
import '../models/material.dart';
import '../services/api_service.dart';

class EditMaterialDialog extends StatefulWidget {
  final MaterialModel material;
  final String token;
  final Function() onMaterialUpdated;

  const EditMaterialDialog({
    Key? key,
    required this.material,
    required this.token,
    required this.onMaterialUpdated,
  }) : super(key: key);

  @override
  _EditMaterialDialogState createState() => _EditMaterialDialogState();
}

class _EditMaterialDialogState extends State<EditMaterialDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _nameController;
  late TextEditingController _initialQtyController;
  late TextEditingController _currentQtyController;
  late TextEditingController _unitCostController;
  late TextEditingController _wacController;
  late String _selectedMou;
  late String _selectedType;

  final List<String> _mouOptions = [
    'Piece', 'Kilogram', 'Gram', 'Liter', 'Milliliter', 'Meter',
    'Centimeter', 'Box', 'Cartoon', 'Ton', 'Pound', 'Ounce',
    'Gallon', 'Bottle', 'Bag', 'Unit', 'Pair', 'Set', 'Bundle', 'Roll'
  ];

  final List<String> _typeOptions = [
    'Finished Goods', 'Raw Material', 'Stationery', 'Byproduct',
    'Oil And Lubricant', 'Fixed Assets', 'Other Inventory'
  ];

  final Map<String, String> _typeMapping = {
    '1': 'Finished Goods',
    '2': 'Raw Material',
    '3': 'Stationery',
    '4': 'Byproduct',
    '5': 'Oil And Lubricant',
    '6': 'Fixed Assets',
    '7': 'Other Inventory',
  };

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.material.code);
    _nameController = TextEditingController(text: widget.material.name);
    _initialQtyController = TextEditingController(text: widget.material.initialQty.toString());
    _currentQtyController = TextEditingController(text: widget.material.currentQty.toString());
    _unitCostController = TextEditingController(text: widget.material.unitCost.toStringAsFixed(2));
    _wacController = TextEditingController(text: widget.material.wac.toStringAsFixed(2));

    _selectedMou = _getValidMouValue(widget.material.mou);
    _selectedType = _convertTypeToName(widget.material.type);
  }

  String _convertTypeToName(String typeValue) {
    if (_typeOptions.contains(typeValue)) return typeValue;
    if (_typeMapping.containsKey(typeValue)) return _typeMapping[typeValue]!;
    final numericValue = int.tryParse(typeValue);
    if (numericValue != null &&
        numericValue > 0 &&
        numericValue <= _typeOptions.length) {
      return _typeOptions[numericValue - 1];
    }
    return _typeOptions.first;
  }

  String _convertNameToType(String typeName) {
    for (var entry in _typeMapping.entries) {
      if (entry.value == typeName) return entry.key;
    }
    final index = _typeOptions.indexOf(typeName);
    return index != -1 ? (index + 1).toString() : '1';
  }

  String _getValidMouValue(String originalValue) {
    if (_mouOptions.contains(originalValue)) return originalValue;
    if (originalValue.isNotEmpty && !_mouOptions.contains(originalValue)) {
      _mouOptions.add(originalValue);
      return originalValue;
    }
    return _mouOptions.first;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _initialQtyController.dispose();
    _currentQtyController.dispose();
    _unitCostController.dispose();
    _wacController.dispose();
    super.dispose();
  }

  Future<void> _updateMaterial() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final initialQty = int.tryParse(_initialQtyController.text) ?? 0;
      final currentQty = int.tryParse(_currentQtyController.text) ?? 0;
      final unitCost = double.tryParse(_unitCostController.text) ?? 0.0;
      final wac = double.tryParse(_wacController.text) ?? 0.0;
      final typeForApi = _convertNameToType(_selectedType);

      final data = {
        'name': _nameController.text,
        'code': _codeController.text,
        'type': typeForApi,
        'mou': _selectedMou,
        'initialQty': initialQty,
        'currentQty': currentQty,
        'unitCost': unitCost,
        'wac': wac,
      };

      // Fixed: Only pass materialId and data - token is handled internally
      await ApiService().updateMaterial(widget.material.id, data);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Material updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
      widget.onMaterialUpdated();
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text,
        String? prefixText,
        String? Function(String?)? validator}) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 800;
    return SizedBox(
      width: isWide ? 320 : double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              prefixText: prefixText,
            ),
            validator: validator ??
                    (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  return null;
                },
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> options,
      void Function(String?) onChanged) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 800;
    return SizedBox(
      width: isWide ? 320 : double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
            ),
            items: options.toSet().toList().map((String v) {
              return DropdownMenuItem<String>(
                value: v,
                child: Text(v),
              );
            }).toList(),
            onChanged: onChanged,
            validator: (val) =>
            val == null || val.isEmpty ? 'Required' : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Edit Material',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),

                const Text('Basic Information',
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _buildField('Material Code *', _codeController),
                    _buildField('Material Name *', _nameController),
                  ],
                ),

                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _buildDropdown('Type *', _selectedType, _typeOptions,
                            (val) {
                          if (val != null) setState(() => _selectedType = val);
                        }),
                    _buildDropdown('Unit of Measure *', _selectedMou,
                        _mouOptions, (val) {
                          if (val != null) setState(() => _selectedMou = val);
                        }),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 16),

                const Text('Quantity Information',
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _buildField(
                      'Initial Quantity',
                      _initialQtyController,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (int.tryParse(v) == null) return 'Enter a valid number';
                        return null;
                      },
                    ),
                    _buildField(
                      'Current Quantity',
                      _currentQtyController,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (int.tryParse(v) == null) return 'Enter a valid number';
                        return null;
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 16),

                const Text('Cost Information',
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _buildField(
                      'Unit Cost (\$)',
                      _unitCostController,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      prefixText: '\$ ',
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Enter a valid number';
                        return null;
                      },
                    ),
                    _buildField(
                      'Weighted Avg Cost (\$)',
                      _wacController,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      prefixText: '\$ ',
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Enter a valid number';
                        return null;
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed:
                      _isLoading ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _updateMaterial,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                          : const Text('Save Changes',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}