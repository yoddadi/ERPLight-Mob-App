import 'package:flutter/material.dart';
import '../models/login_response.dart';
import '../services/api_service.dart';
import 'login_page.dart';
import 'users_page.dart';
import '../screens/materials_management_screen.dart';
import '../screens/employee_list_screen.dart';
import 'purchasemanagementpage.dart';
import '../screens/sales_management_screen.dart';
import '../pages/collection_transaction_page.dart';
import '../pages/disbursement_transaction_page.dart';
import 'stock_transfer_page.dart';
import 'Customer_Management_page.dart';
import 'dashboard_page.dart';
import 'Additional_Parties_Page.dart';

class SupplierManagementPage extends StatefulWidget {
  final LoginData loginData;
  const SupplierManagementPage({super.key, required this.loginData});

  @override
  State<SupplierManagementPage> createState() => _SupplierManagementPageState();
}

class Supplier {
  final String code;
  final String name;
  final String type;
  final String accountNo;
  final double openingBalance;
  final double currentBalance;
  final bool isActive;

  Supplier({
    required this.code,
    required this.name,
    required this.type,
    required this.accountNo,
    required this.openingBalance,
    required this.currentBalance,
    required this.isActive,
  });
}

class _SupplierManagementPageState extends State<SupplierManagementPage> {
  final ApiService _apiService = ApiService();
  List<Supplier> _suppliers = [];
  List<Supplier> _filteredSuppliers = [];
  bool _loading = true;
  String _searchQuery = '';
  String _errorMessage = '';
  int _totalSuppliers = 0;
  double _totalPayables = 0.0;
  bool _showCompanyColumn = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    setState(() {
      _loading = true;
      _errorMessage = '';
    });

    try {
      await Future.delayed(const Duration(seconds: 1)); // simulate API delay
      final sampleSuppliers = [
        Supplier(code: 'SU-0001', name: 'Tesfaye Nusase', type: 'PIC', accountNo: '100053434', openingBalance: 800000, currentBalance: 800000, isActive: true),
        Supplier(code: 'SU-0002', name: 'Muluqeta Muae', type: 'PIC', accountNo: '10004353', openingBalance: 500000, currentBalance: 500000, isActive: true),
        Supplier(code: 'SU-0003', name: 'Bekle Mola', type: 'PIC', accountNo: '1005365', openingBalance: 30000, currentBalance: 30000, isActive: true),
        Supplier(code: 'SU-0004', name: 'Amsalu Demitu', type: 'PIC', accountNo: '10004332', openingBalance: 700000, currentBalance: 700000, isActive: true),
        Supplier(code: 'SU-0005', name: 'Bialle Gimo', type: 'PIC', accountNo: '1005343', openingBalance: 60000, currentBalance: 60000, isActive: true),
      ];

      setState(() {
        _suppliers = sampleSuppliers;
        _filteredSuppliers = sampleSuppliers;
        _totalSuppliers = sampleSuppliers.length;
        _totalPayables = sampleSuppliers.fold(0.0, (sum, s) => sum + s.currentBalance);
      });
    } catch (e) {
      setState(() => _errorMessage = 'Failed to load suppliers: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _filterSuppliers(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredSuppliers = _suppliers;
      } else {
        _filteredSuppliers = _suppliers.where((s) {
          return s.code.toLowerCase().contains(query.toLowerCase()) ||
              s.name.toLowerCase().contains(query.toLowerCase()) ||
              s.type.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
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

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      elevation: 2,
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.black54)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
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
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DashboardPage(loginData: widget.loginData),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_alt_outlined),
              title: const Text('Users'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UsersPage(loginData: widget.loginData),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('Materials'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MaterialsManagementScreen(loginData: widget.loginData),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_alt_outlined),
              title: const Text('Employees'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EmployeeListScreen(loginData: widget.loginData),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('Purchases'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PurchasesManagementPage(loginData: widget.loginData),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.sell),
              title: const Text('Sales'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SalesManagementScreen(loginData: widget.loginData),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.wallet_travel),
              title: const Text('Collection Transaction'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CollectionTransactionPage(loginData: widget.loginData)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Payment Disbursement'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DisbursementTransactionPage(loginData: widget.loginData),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: const Text('Stock Transfer'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StockTransferPage(
                      token: widget.loginData.token!,
                      loginData: widget.loginData,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Customers"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => CustomerPage(
                      token: widget.loginData.token!,
                      loginData: widget.loginData,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.business),
              title: const Text('Suppliers'),
              selected: true,
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Additional Parties'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdditionalPartiesPage(loginData: widget.loginData),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header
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
                        d.companyName ?? "Company",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  PopupMenuButton<String>(
                    icon: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Text(
                        _getInitials(d.fullName),
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onSelected: (value) {
                      if (value == 'logout') {
                        _logout();
                      } else if (value == 'profile') {
                        // Handle profile
                      } else if (value == 'update_account') {
                        // Handle update account
                      } else if (value == 'settings') {
                        // Handle settings
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'profile',
                        child: Text('Profile'),
                      ),
                      const PopupMenuItem<String>(
                        value: 'update_account',
                        child: Text('Update Account'),
                      ),
                      const PopupMenuItem<String>(
                        value: 'settings',
                        child: Text('Settings'),
                      ),
                      const PopupMenuItem<String>(
                        value: 'logout',
                        child: Text('Logout'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage.isNotEmpty
                  ? Center(child: Text(_errorMessage))
                  : Column(
                children: [
                  // Stats
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard('Suppliers', _totalSuppliers.toString(), Colors.blue),
                        _buildStatCard('Payables', '\$${_totalPayables.toStringAsFixed(2)}', Colors.green),
                      ],
                    ),
                  ),

                  // Search bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search suppliers...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onChanged: _filterSuppliers,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Supplier List
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _filteredSuppliers.length,
                      itemBuilder: (context, index) {
                        final s = _filteredSuppliers[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        s.name,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    Icon(
                                      s.isActive ? Icons.check_circle : Icons.cancel,
                                      color: s.isActive ? Colors.green : Colors.red,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text('Code: ${s.code}', style: const TextStyle(fontSize: 14, color: Colors.black54)),
                                Text('Type: ${s.type}', style: const TextStyle(fontSize: 14, color: Colors.black54)),
                                Text('Account: ${s.accountNo}', style: const TextStyle(fontSize: 14, color: Colors.black54)),
                                if (_showCompanyColumn) Text('Company: Demo Ltd.', style: const TextStyle(fontSize: 14, color: Colors.black54)),
                                const Divider(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Opening: \$${s.openingBalance.toStringAsFixed(2)}'),
                                    Text('Current: \$${s.currentBalance.toStringAsFixed(2)}'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Footer Actions
                  Container(
                    color: Colors.grey.shade100,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        const Text(
                          'All Companies',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                // Export functionality
                              },
                              icon: const Icon(Icons.download),
                              label: const Text('Export'),
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                // Upload opening balance functionality
                              },
                              icon: const Icon(Icons.upload),
                              label: const Text('Upload Opening Balance'),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Checkbox(
                              value: _showCompanyColumn,
                              onChanged: (val) {
                                setState(() => _showCompanyColumn = val ?? true);
                              },
                            ),
                            const Text('Show Company Column'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}