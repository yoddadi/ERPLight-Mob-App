// lib/screens/material_registration_screen.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/material.dart';
import '../models/login_response.dart';
import '../pages/login_page.dart';
import '../services/api_service.dart';

class MaterialRegistrationScreen extends StatefulWidget {
  final LoginData loginData;
  final MaterialModel? material;

  const MaterialRegistrationScreen({super.key, required this.loginData, this.material});

  @override
  State<MaterialRegistrationScreen> createState() => _MaterialRegistrationScreenState();
}

class _MaterialRegistrationScreenState extends State<MaterialRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController codeController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  String selectedType = 'RawMaterial';
  String selectedMou = 'Kilogram';
  bool isLoading = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();

    if (widget.material != null) {
      final material = widget.material!;
      codeController.text = material.code;
      nameController.text = material.name;
      priceController.text = material.unitCost.toString();
      quantityController.text = material.initialQty.toString();
      selectedType = material.type;
      selectedMou = material.mou;
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Logout"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("User: ${widget.loginData.fullName ?? '-'}"),
            Text("Company: ${widget.loginData.companyName ?? '-'}"),
            const SizedBox(height: 16),
            const Text("Do you really want to log out?"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _busy = true);
    try {
      await ApiService().logout();
    } catch (_) {}
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
    );
    if (mounted) setState(() => _busy = false);
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return "U";
    final parts = name.trim().split(" ");
    if (parts.length == 1) {
      return parts[0].substring(0, 2).toUpperCase();
    } else {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.loginData;

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    child: Text(
                      _getInitials(d.fullName),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    d.fullName ?? "User",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    d.companyName ?? "Company",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_alt_outlined),
              title: const Text('Users'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('Materials'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.blue,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Builder(
                        builder: (ctx) => IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () => Scaffold.of(ctx).openDrawer(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.material == null ? 'Register New Material' : 'Edit Material',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _logout,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Text(
                        _getInitials(d.fullName),
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      const Text('Material Code'),
                      TextFormField(
                        controller: codeController,
                        decoration: const InputDecoration(
                          hintText: 'Enter material code',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter material code';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text('Material Name'),
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          hintText: 'Enter material name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter material name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text('Measurement Unit (MoU)'),
                      DropdownButtonFormField<String>(
                        value: selectedMou,
                        items: ['Kilogram', 'Piece', 'Liter', 'Box']
                            .map((unit) => DropdownMenuItem(
                          value: unit,
                          child: Text(unit),
                        ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedMou = value!;
                          });
                        },
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Price'),
                      TextFormField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Initial Unit Cost',
                          border: OutlineInputBorder(),
                          prefixText: '\$ ',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter price';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text('Material Type'),
                      DropdownButtonFormField<String>(
                        value: selectedType,
                        items: ['RawMaterial', 'FinishedGoods']
                            .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedType = value!;
                          });
                        },
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Initial Quantity'),
                      TextFormField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Enter initial quantity',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter quantity';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _saveMaterial,
                              child: const Text('Save Material'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveMaterial() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      try {
        // ✅ Map string to int for Type
        int typeValue = selectedType == 'FinishedGoods' ? 1 : 0;

        // ✅ Map string to int for MoU
        int mouValue = 0;
        if (selectedMou == 'Piece') mouValue = 1;
        else if (selectedMou == 'Liter') mouValue = 2;
        else if (selectedMou == 'Box') mouValue = 3;

        // ✅ Get quantity
        final qty = int.parse(quantityController.text);

        // ✅ Build payload matching web app
        final materialData = {
          'companyID': widget.loginData.companyID ?? "93e606a5-d903-4463-9d48-9d628feb02fb",
          'Code': codeController.text,
          'Name': nameController.text,
          'MoU': mouValue,
          'Type': typeValue,
          'InitialQuantity': qty,
          'UnitCost': double.parse(priceController.text),
          'CurrentQuantity': qty,
          'WeigtedAvgCost': double.parse(priceController.text),
          'reorderPoint': 1, // ← Required by server
        };

        // ✅ Send to correct endpoint
        final response = await http.post(
          Uri.parse('http://196.189.188.231:7004/api/Material'),
          headers: {
            'Authorization': 'Bearer ${widget.loginData.token}',
            'Content-Type': 'application/json',
            'Origin': 'http://196.189.188.231:7004',
            'Referer': 'http://196.189.188.231:7004/materials',
          },
          body: jsonEncode(materialData),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Material saved successfully')),
          );
          Navigator.pop(context, true);
        } else {
          final errorBody = await response.body;
          print('Error: $errorBody');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed: ${response.statusCode}\n$errorBody')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    codeController.dispose();
    nameController.dispose();
    priceController.dispose();
    quantityController.dispose();
    super.dispose();
  }
}