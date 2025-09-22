import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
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
import 'Supplier_Management_Page.dart';
import 'Additional_Parties_Page.dart';
import 'stock_adjustment_page.dart';
import 'dashboard_page.dart';

class StockAdjustmentAddingPage extends StatefulWidget {
  final LoginData loginData;
  const StockAdjustmentAddingPage({super.key, required this.loginData});
  @override
  State<StockAdjustmentAddingPage> createState() =>
      _StockAdjustmentAddingPageState();
}

class _StockAdjustmentAddingPageState
    extends State<StockAdjustmentAddingPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<dynamic> _adjustments = [];
  String _errorMessage = '';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadAdjustments();
  }

  Future<void> _loadAdjustments() async {
    setState(() {
      _loading = true;
      _errorMessage = '';
    });
    try {
      final companyId = widget.loginData.companyID;
      if (companyId == null) {
        throw Exception('Company ID not available in login data');
      }

      final response = await http.post(
        Uri.parse(
            'http://196.189.188.231:7002/api/StockAdjustment/search-add-subtract-vouchers'),
        headers: {
          'Authorization': 'Bearer ${widget.loginData.token!}',
          'Content-Type': 'application/json',
          'accept': 'text/plain',
        },
        body: json.encode({
          'companyId': companyId,
          'pageNumber': 1,
          'pageSize': 100,
          'searchQuery': _searchQuery,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        List<dynamic> extractedAdjustments =
        _extractListFromResponse(responseData);

        setState(() {
          _adjustments = extractedAdjustments;
          _loading = false;
        });
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Token may be expired or invalid.');
      } else {
        throw Exception(
            'Failed to load adjustments: ${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load data: $e. Pull down to refresh.';
        _loading = false;
        _adjustments = [];
      });
    }
  }

  List<dynamic> _extractListFromResponse(dynamic responseData) {
    if (responseData is List) return responseData;
    if (responseData is Map) {
      final map = Map<String, dynamic>.from(responseData);
      if (map['data'] is List) return List.from(map['data']);
      if (map['items'] is List) return List.from(map['items']);
      if (map['results'] is List) return List.from(map['results']);
      if (map['content'] is List) return List.from(map['content']);
      if (map['records'] is List) return List.from(map['records']);
      for (var key in map.keys) {
        if (map[key] is List) return List.from(map[key]);
        if (map[key] is Map) {
          final nested = _extractListFromResponse(map[key]);
          if (nested.isNotEmpty) return nested;
        }
      }
    }
    return [];
  }

  List<dynamic> get _filteredAdjustments {
    if (_searchQuery.isEmpty) return _adjustments;
    return _adjustments.where((adj) {
      final adjMap = _convertToAdjMap(adj);
      final voucherNo = adjMap['voucherNumber']?.toString().toLowerCase() ?? '';
      final referenceNo =
          adjMap['referenceNumber']?.toString().toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      return voucherNo.contains(query) || referenceNo.contains(query);
    }).toList();
  }

  Map<String, dynamic> _convertToAdjMap(dynamic adj) {
    if (adj is Map<String, dynamic>) return adj;
    if (adj is Map) return Map<String, dynamic>.from(adj);
    return {};
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildAdjustmentRow(dynamic adj, int index) {
    final adjMap = _convertToAdjMap(adj);
    final voucherNo = adjMap['voucherNumber']?.toString() ?? 'N/A';
    final date = adjMap['date']?.toString() ?? 'N/A';
    final mode = adjMap['mode']?.toString() ?? 'N/A';
    final referenceNo = adjMap['referenceNumber']?.toString() ?? 'N/A';
    final status = adjMap['status']?.toString() ?? 'Unknown';
    final createdBy = adjMap['createdBy']?.toString() ?? 'Unknown';
    final totalValue = adjMap['totalValue']?.toString() ?? '\$0.00';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(voucherNo,
                style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text("Date: $date"),
            Text("Mode: $mode"),
            Text("Reference: $referenceNo"),
            Row(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text("By: $createdBy"),
              ],
            ),
            const SizedBox(height: 6),
            Text("Value: $totalValue"),
            const SizedBox(height: 6),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_red_eye),
                  onPressed: () {},
                  tooltip: 'View Details',
                ),
                IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.grey),
                  onPressed: () {},
                  tooltip: 'Reject',
                ),
                IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  onPressed: () {},
                  tooltip: 'Approve',
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.loginData;

    return Scaffold(
      drawer: _buildDrawer(d),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(d),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadAdjustments,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMetrics(),
                      const SizedBox(height: 16),
                      _buildSearchBar(),
                      const SizedBox(height: 12),
                      _buildActionButtons(),
                      const SizedBox(height: 20),
                      const Text(
                        'Stock Adjustments',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      if (_loading)
                        const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            ))
                      else if (_errorMessage.isNotEmpty)
                        Text(_errorMessage,
                            style: TextStyle(color: Colors.red[700]))
                      else if (_filteredAdjustments.isEmpty)
                          const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text('No adjustments found',
                                    style: TextStyle(color: Colors.grey)),
                              ))
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _filteredAdjustments.length,
                            itemBuilder: (ctx, i) =>
                                _buildAdjustmentRow(_filteredAdjustments[i], i),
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

  // --- UI Helpers ---

  Widget _buildMetrics() {
    final metrics = [
      {'value': '1', 'label': 'Pending', 'color': Colors.blue},
      {'value': '2', 'label': 'Approved', 'color': Colors.green},
      {'value': '\$160k', 'label': 'Total Value', 'color': Colors.cyan},
      {'value': '1', 'label': 'Rejected', 'color': Colors.red},
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
      itemBuilder: (ctx, i) {
        final m = metrics[i];
        return Card(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(m['value'] as String,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: m['color'] as Color)),
                const SizedBox(height: 6),
                Text(m['label'] as String,
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search by Voucher or Reference...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onChanged: (val) => setState(() => _searchQuery = val),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Adjustment'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue, padding: const EdgeInsets.all(12)),
            onPressed: () {},
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.download),
            label: const Text('Export'),
            onPressed: () {},
          ),
        )
      ],
    );
  }

  Widget _buildHeader(LoginData d) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
              Text(d.companyName ?? "Company",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                _getInitials(d.fullName),
                style: const TextStyle(
                    color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ),
            onSelected: (value) {
              if (value == 'logout') _logout();
            },
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'profile', child: Text('Profile')),
              PopupMenuItem(value: 'settings', child: Text('Settings')),
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
    );
  }

  Drawer _buildDrawer(LoginData d) {
    return Drawer(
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
                  child: Text(_getInitials(d.fullName),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Text(d.fullName ?? "User",
                    style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
                Text(d.companyName ?? "Company",
                    style:
                    const TextStyle(fontSize: 14, color: Colors.white70)),
              ],
            ),
          ),
          // menu items
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => DashboardPage(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.people_alt_outlined),
            title: const Text('Users'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => UsersPage(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text('Materials'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        MaterialsManagementScreen(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Employees'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => EmployeeListScreen(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text('Purchases'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => PurchasesManagementPage(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.sell),
            title: const Text('Sales'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => SalesManagementScreen(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.wallet_travel),
            title: const Text('Collection Transaction'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        CollectionTransactionPage(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('Payment Disbursement'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        DisbursementTransactionPage(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: const Text('Stock Transfer'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => StockTransferPage(
                        token: d.token!, loginData: d)),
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
                    builder: (_) =>
                        CustomerPage(token: d.token!, loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.business),
            title: const Text('Suppliers'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        SupplierManagementPage(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Additional Parties'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AdditionalPartiesPage(loginData: d)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Stock Adjustment'),
            selected: true,
            selectedTileColor: Colors.blue.withOpacity(0.2),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => StockAdjustmentPage(loginData: d)),
              );
            },
          ),
        ],
      ),
    );
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return "U";
    final parts = name.trim().split(" ");
    if (parts.length == 1) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Logout"),
        content: Text(
            "Do you really want to log out?\nUser: ${widget.loginData.fullName ?? '-'}\nCompany: ${widget.loginData.companyName ?? '-'}"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Cancel")),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("Logout")),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiService().logout();
    } catch (_) {}
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
    );
  }
}
