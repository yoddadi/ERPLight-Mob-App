import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/login_response.dart';
import '../services/api_service.dart';
import '../models/material.dart';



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
      'material_Id': materialId,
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

class VoucherItemCard extends StatefulWidget {
  final VoucherDetailItem item;
  final List<Map<String, dynamic>> materials;
  final Function(VoucherDetailItem) onUpdated;
  final VoidCallback onRemoved;

  const VoucherItemCard({
    super.key,
    required this.item,
    required this.materials,
    required this.onUpdated,
    required this.onRemoved,
  });

  @override
  State<VoucherItemCard> createState() => _VoucherItemCardState();
}

class _VoucherItemCardState extends State<VoucherItemCard> {
  late VoucherDetailItem _item;
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitCostController = TextEditingController();
  final TextEditingController _vatController = TextEditingController();
  final TextEditingController _wthController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _quantityController.text = _item.quantity.toString();
    _unitCostController.text = _item.unitCost.toString();
    _vatController.text = _item.vat.toString();
    _wthController.text = _item.wth.toString();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitCostController.dispose();
    _vatController.dispose();
    _wthController.dispose();
    super.dispose();
  }

  void _updateMaterial(String? selectedMaterialId) {
    if (selectedMaterialId == null || selectedMaterialId.isEmpty) return;

    final material = widget.materials.firstWhere(
          (m) => m['id'] == selectedMaterialId,
      orElse: () => {},
    );

    if (material.isNotEmpty) {
      setState(() {
        _item.materialId = material['id'];
        _item.materialName = material['name'];
        _item.materialCode = material['code'];
        _item.unitCost = (material['defaultUnitCost'] as num?)?.toDouble() ?? 0.0;
        _item.vat = material['defaultVat'] ?? 13;
        _item.wth = material['defaultWth'] ?? 10;

        _unitCostController.text = _item.unitCost.toString();
        _vatController.text = _item.vat.toString();
        _wthController.text = _item.wth.toString();
      });
      widget.onUpdated(_item);
    }
  }

  void _updateQuantity(String value) {
    int qty = int.tryParse(value) ?? 1;
    if (qty < 1) qty = 1;
    setState(() {
      _item.quantity = qty;
      _quantityController.text = qty.toString();
    });
    widget.onUpdated(_item);
  }

  void _updateUnitCost(String value) {
    double cost = double.tryParse(value) ?? 0.0;
    setState(() {
      _item.unitCost = cost;
      _unitCostController.text = cost.toString();
    });
    widget.onUpdated(_item);
  }

  void _updateVat(String value) {
    int v = int.tryParse(value) ?? 0;
    setState(() {
      _item.vat = v;
      _vatController.text = v.toString();
    });
    widget.onUpdated(_item);
  }

  void _updateWth(String value) {
    int w = int.tryParse(value) ?? 0;
    setState(() {
      _item.wth = w;
      _wthController.text = w.toString();
    });
    widget.onUpdated(_item);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _item.materialId.isEmpty ? null : _item.materialId,
                    items: widget.materials.isEmpty
                        ? [const DropdownMenuItem(value: 'loading', child: Text('Loading materials...'))]
                        : [
                      const DropdownMenuItem(value: null, child: Text('Select Material *')),
                      ...widget.materials.map((material) {
                        return DropdownMenuItem<String>(
                          value: material['id'],
                          child: Text('${material['name']} (${material['code']})'),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      if (value != null && value != 'loading') {
                        _updateMaterial(value);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Material *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: widget.onRemoved,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Qty *',
                      border: OutlineInputBorder(),
                    ),
                    controller: _quantityController,
                    onChanged: _updateQuantity,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Unit Cost *',
                      border: OutlineInputBorder(),
                    ),
                    controller: _unitCostController,
                    onChanged: _updateUnitCost,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'VAT %',
                      border: OutlineInputBorder(),
                    ),
                    controller: _vatController,
                    onChanged: _updateVat,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'WTH %',
                      border: OutlineInputBorder(),
                    ),
                    controller: _wthController,
                    onChanged: _updateWth,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Subtotal: \$${(_item.quantity * _item.unitCost).toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class AddPurchaseVoucherPage extends StatefulWidget {
  final LoginData loginData;
  const AddPurchaseVoucherPage({super.key, required this.loginData});

  @override
  State<AddPurchaseVoucherPage> createState() =>
      _AddPurchaseVoucherPageState();
}

class _AddPurchaseVoucherPageState extends State<AddPurchaseVoucherPage> {
  final ApiService _apiService = ApiService();
  bool _busy = false;

  // Voucher Header Fields
  final TextEditingController _referenceNoController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _supplierNameController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _selectedSupplierId;

  // Items List
  List<VoucherDetailItem> _items = [];

  // Dropdown Data
  List<Map<String, dynamic>> _companies = [];
  List<Map<String, dynamic>> _suppliers = [];
  List<Map<String, dynamic>> _materials = [];
  String? _selectedCompanyId;

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
  }

  @override
  void dispose() {
    _referenceNoController.dispose();
    _descriptionController.dispose();
    _supplierNameController.dispose();
    super.dispose();
  }

  Future<void> _loadDropdownData() async {
    try {
      // Load Companies
      final companyRes = await _apiService.getCompanies();
      if (companyRes is List) {
        setState(() {
          _companies = companyRes
              .where((c) => c['id'] != null && c['name'] != null)
              .map((c) => <String, dynamic>{
            'id': c['id'].toString(),
            'name': c['name'].toString(),
          })
              .toList();

          if (widget.loginData.companyID != null) {
            final companyIdStr = widget.loginData.companyID.toString();
            if (_companies.any((c) => c['id'] == companyIdStr)) {
              _selectedCompanyId = companyIdStr;
            }
          }
        });
      }

      // Load Suppliers
      final supplierRes = await _apiService.getSuppliers(widget.loginData.token!);
      if (supplierRes is List) {
        setState(() {
          _suppliers = supplierRes
              .where((s) => s['id'] != null)
              .map((s) {
            final id = s['id'].toString();
            final name = s['name'] ?? s['fullName'] ?? s['supplierName'] ?? 'Unknown Supplier $id';
            return <String, dynamic>{
              'id': id,
              'name': name.toString(),
            };
          })
              .toList();
        });
      }

      // ✅ ✅ ✅ FIXED MATERIALS SECTION — NO MORE ERRORS ✅ ✅ ✅
      final materials = await _apiService.getMaterials();
      if (materials is List) {
        setState(() {
          _materials = materials
              .map((m) {
            // 👇 CAST TO DYNAMIC TO BYPASS ANALYZER FALSE POSITIVE
            final dynamic dm = m;

            if (dm is MaterialModel) {
              return <String, dynamic>{
                'id': dm.id,
                'name': dm.name,
                'code': dm.code,
                'defaultUnitCost': dm.unitCost,
                'defaultVat': 13,
                'defaultWth': 10,
              };
            } else if (dm is Map<String, dynamic>) {
              return <String, dynamic>{
                'id': (dm['id'] ?? '').toString(),
                'name': (dm['name'] ?? 'Unknown').toString(),
                'code': (dm['code'] ?? '').toString(),
                'defaultUnitCost': (dm['unitCost'] as num?)?.toDouble() ?? 0.0,
                'defaultVat': (dm['vat'] as int?) ?? 13,
                'defaultWth': (dm['wth'] as int?) ?? 10,
              };
            } else {
              return <String, dynamic>{
                'id': '',
                'name': 'Unknown Material',
                'code': '',
                'defaultUnitCost': 0.0,
                'defaultVat': 13,
                'defaultWth': 10,
              };
            }
          })
              .where((mapped) {
            final id = mapped['id'];
            return id is String && id.isNotEmpty;
          })
              .toList();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load data: $e')),
      );
    }
  }

  void _addItem() {
    setState(() {
      _items.add(VoucherDetailItem(
        materialId: '',
        materialName: '',
        materialCode: '',
        quantity: 1,
        unitCost: 0.0,
        vat: 13, // ✅ Default to match backend
        wth: 10, // ✅ Default to match backend
      ));
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _updateItem(int index, VoucherDetailItem updatedItem) {
    setState(() {
      _items[index] = updatedItem;
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitVoucher() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item.')),
      );
      return;
    }

    if (_referenceNoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reference No is required.')),
      );
      return;
    }

    if (_selectedSupplierId == null || _selectedSupplierId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a supplier.')),
      );
      return;
    }

    if (_selectedCompanyId == null || _selectedCompanyId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a company.')),
      );
      return;
    }

    setState(() => _busy = true);

    try {
      final voucherId = Uuid().v4();
      final voucherNo = 'GRNKA${voucherId.substring(voucherId.length - 4)}/25';

      final companyName = _companies.firstWhere((c) => c['id'] == _selectedCompanyId)['name'];

      final voucherData = {
        "data": {
          "voucher": {
            "id": voucherId,
            "companyID": _selectedCompanyId,
            "companyName": companyName,
            "totalCost": _calculateTotalCost(),
            "totalVAT": _calculateTotalVAT(),
            "totalWTH": _calculateTotalWTH(),
            "supplierId": _selectedSupplierId,
            "supplierName": _supplierNameController.text.trim(),
            "type": "CashBasedPurchase",
            "location": 0,
            "referenceNo": _referenceNoController.text.trim(),
            "voucherNo": voucherNo,
            "voucherDate": _selectedDate.toIso8601String(),
            "createdBy": widget.loginData.userID,
            "creatorName": widget.loginData.fullName,
            "approvedBy": widget.loginData.userID,
            "approverName": widget.loginData.fullName,
            "cancelledBy": null,
            "cancellerName": null,
            "currentStatus": "Prepared",
            "documents": null,
            "createdDate": DateTime.now().toIso8601String(),
            "updatedDate": null,
            "state": true,
            "description": _descriptionController.text.trim(),
          },
          "details": _items.map((item) => item.toJson(voucherId, _supplierNameController.text.trim())).toList()
        },
        "message": "Stock receiving voucher with details created successfully."
      };

      final response = await _apiService.postJson('/api/StockReceivingVoucherDetail/atomic', voucherData);

      if (response != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Voucher submitted successfully!')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _busy = false);
    }
  }

  double _calculateTotalCost() {
    return _items.fold(0.0, (sum, item) => sum + (item.quantity * item.unitCost));
  }

  double _calculateTotalVAT() {
    return _items.fold(0.0, (sum, item) => sum + (item.quantity * item.unitCost * item.vat / 100));
  }

  double _calculateTotalWTH() {
    return _items.fold(0.0, (sum, item) => sum + (item.quantity * item.unitCost * item.wth / 100));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Purchase Voucher'),
        actions: [
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Voucher Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 12),

              // Company Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCompanyId,
                hint: const Text('Select Company *'),
                items: _companies.isEmpty
                    ? [const DropdownMenuItem(value: 'loading', child: Text('Loading companies...'))]
                    : [
                  const DropdownMenuItem(value: '', child: Text('Select Company *')),
                  ..._companies.map((company) {
                    return DropdownMenuItem<String>(
                      value: company['id'],
                      child: Text(company['name']),
                    );
                  }).toList(),
                ],
                onChanged: (value) {
                  if (value != null && value.isNotEmpty && value != 'loading') {
                    setState(() {
                      _selectedCompanyId = value;
                    });
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Company *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Reference No
              TextField(
                controller: _referenceNoController,
                decoration: const InputDecoration(
                  labelText: 'Reference No *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Description
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Supplier Dropdown
              DropdownButtonFormField<String>(
                value: _selectedSupplierId,
                hint: const Text('Select Supplier *'),
                items: _suppliers.isEmpty
                    ? [const DropdownMenuItem(value: 'loading', child: Text('Loading suppliers...'))]
                    : [
                  const DropdownMenuItem(value: '', child: Text('Select Supplier *')),
                  ..._suppliers.map((supplier) {
                    return DropdownMenuItem<String>(
                      value: supplier['id'],
                      child: Text(supplier['name']),
                    );
                  }).toList(),
                ],
                onChanged: (value) {
                  if (value != null && value.isNotEmpty && value != 'loading') {
                    setState(() {
                      _selectedSupplierId = value;
                      final selectedSupplier = _suppliers.firstWhere(
                            (s) => s['id'] == value,
                        orElse: () => {'name': 'Unknown'},
                      );
                      _supplierNameController.text = selectedSupplier['name'] ?? '';
                    });
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Supplier *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Date Picker
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Voucher Date *',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(_selectedDate.toString().split(' ')[0]),
                ),
              ),
              const SizedBox(height: 24),

              // Items Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.green),
                    onPressed: _addItem,
                    tooltip: 'Add Item',
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Items List
              if (_items.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No items added. Tap + to add.', style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    return VoucherItemCard(
                      item: _items[index],
                      materials: _materials,
                      onUpdated: (updated) => _updateItem(index, updated),
                      onRemoved: () => _removeItem(index),
                    );
                  },
                ),
              const SizedBox(height: 24),

              // Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Summary', style: Theme.of(context).textTheme.titleMedium),
                      const Divider(),
                      _buildSummaryRow('Total Cost', '\$${_calculateTotalCost().toStringAsFixed(2)}'),
                      _buildSummaryRow('Total VAT (13%)', '\$${_calculateTotalVAT().toStringAsFixed(2)}'),
                      _buildSummaryRow('Total WHT (10%)', '\$${_calculateTotalWTH().toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _submitVoucher,
                  child: const Text('SUBMIT VOUCHER'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}