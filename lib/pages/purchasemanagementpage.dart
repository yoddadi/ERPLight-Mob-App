import 'package:flutter/material.dart';
import '../models/login_response.dart';
import '../services/api_service.dart';
import '../pages/add_purchase_voucher_page.dart';
import 'dashboard_page.dart';
import '../models/stock_receiving_voucher.dart';
import 'users_page.dart';
import '../screens/materials_management_screen.dart';
import '../screens/employee_list_screen.dart';
import 'login_page.dart';
import '../screens/sales_management_screen.dart';
import '../pages/collection_transaction_page.dart';
import '../pages/disbursement_transaction_page.dart';
import 'stock_transfer_page.dart';
import 'Customer_Management_page.dart';
import 'Supplier_Management_Page.dart';
import 'Additional_Parties_Page.dart';


class PurchasesManagementPage extends StatefulWidget {
  final LoginData loginData;
  const PurchasesManagementPage({super.key, required this.loginData});

  @override
  State<PurchasesManagementPage> createState() =>
      _PurchasesManagementPageState();
}

class _PurchasesManagementPageState extends State<PurchasesManagementPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _busy = false;
  String _errorMessage = '';
  List<StockReceivingVoucherModel> _receivingVouchers = [];
  Map<String, dynamic> _summaryData = {
    'totalPurchases': 0,
    'totalValue': 0.0,
    'averageOrder': 0.0,
    'pendingApproval': 0,
  };
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPurchasesData();
  }

  Future<void> _loadPurchasesData() async {
    setState(() {
      _loading = true;
      _errorMessage = '';
    });
    try {
      // Fetch data using the paginated endpoint for consistency with the web app
      final vouchers = await _apiService.getStockReceivingVouchers();

      double totalValue = 0.0;
      int totalPurchases = vouchers.length;
      int pendingApproval = 0;

      for (var v in vouchers) {
        // Sum quantity for totalValue (as per your second example)
        if (v.items != null) {
          for (var item in v.items!) {
            totalValue += item.quantity ?? 0;
          }
        }
        // Count any voucher with items as pending (as per your second example)
        if (v.items != null && v.items!.isNotEmpty) {
          pendingApproval++;
        }
      }

      double averageOrder =
      totalPurchases > 0 ? totalValue / totalPurchases : 0.0;

      setState(() {
        _receivingVouchers = vouchers;
        _summaryData = {
          'totalPurchases': totalPurchases,
          'totalValue': totalValue,
          'averageOrder': averageOrder,
          'pendingApproval': pendingApproval,
        };
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load purchases data: $e';
        _loading = false;
      });
    }
  }

  Future<void> _searchVouchers(String query) async {
    if (query.isEmpty) {
      _loadPurchasesData();
      return;
    }
    setState(() {
      _loading = true;
    });
    try {
      // Use the paginated search endpoint
      final results = await _apiService.searchStockReceivingVouchers(query);
      setState(() {
        _receivingVouchers = results;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Search failed: $e';
        _loading = false;
      });
    }
  }

  Future<void> _createNewVoucher() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPurchaseVoucherPage(loginData: widget.loginData),
      ),
    );

    if (result == true) {
      _loadPurchasesData(); // Refresh list if saved
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voucher created successfully!')),
      );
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

  Widget _buildMetricCard(String title, dynamic value, String subtitle) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 6),
            Text(
              value is double
                  ? value.toStringAsFixed(2)
                  : value.toString(),
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 2),
            Text(subtitle,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherRow(StockReceivingVoucherModel voucher) {
    double totalCost = 0.0;
    if (voucher.items != null) {
      for (var item in voucher.items!) {
        totalCost += item.quantity ?? 0; // Sum quantity for display
      }
    }
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(voucher.voucherNumber ?? 'N/A',
                style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(voucher.receivedDate != null
                ? _formatDate(voucher.receivedDate!)
                : 'N/A'),
            Text("Supplier: ${voucher.supplierName ?? 'N/A'}"),
            Text(
              'Total Items: ${voucher.items?.length ?? 0}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'PENDING',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.visibility, size: 20),
                onPressed: () {
                  // Navigate to details page
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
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
                      _getInitials(widget.loginData.fullName),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(widget.loginData.fullName ?? "User",
                      style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                  Text(widget.loginData.companyName ?? "Company",
                      style:
                      const TextStyle(fontSize: 14, color: Colors.white70)),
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
                      builder: (_) =>
                          DashboardPage(loginData: widget.loginData)),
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
                    builder: (_) =>
                        MaterialsManagementScreen(loginData: widget.loginData),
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
                    builder: (_) =>
                        EmployeeListScreen(loginData: widget.loginData),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('Purchases'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.sell), // Sales icon
              title: const Text('Sales'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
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
                // This line closes the navigation drawer
                Navigator.pop(context);
                // This line navigates to the new page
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
                Navigator.pop(context); // Close the drawer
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
                      loginData: widget.loginData, // Add this line
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Customers"),
              onTap: () {
                Navigator.pop(context); // Added missing pop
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
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SupplierManagementPage(loginData: widget.loginData),
                  ),
                );
              },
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
      floatingActionButton: FloatingActionButton(
        onPressed: _createNewVoucher,
        child: const Icon(Icons.add),
        tooltip: 'Create New Voucher',
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.blue,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Builder(
                      builder: (ctx) => IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () => Scaffold.of(ctx).openDrawer(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(widget.loginData.companyName ?? "Company",
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                  ]),
                  PopupMenuButton<String>(
                    icon: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Text(_getInitials(widget.loginData.fullName),
                          style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold)),
                    ),
                    onSelected: (value) {
                      if (value == 'logout') {
                        _logout();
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
                  )
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage.isNotEmpty
                  ? Center(child: Text(_errorMessage))
                  : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Purchases Management",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text(
                        "Manage stock receiving vouchers and purchases",
                        style: TextStyle(
                            fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 24),
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: isSmallScreen ? 2 : 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildMetricCard("Total Purchases", _summaryData['totalPurchases'], "Count"),
                        _buildMetricCard("Total Value", _summaryData['totalValue'], "Amount"),
                        _buildMetricCard("Average Order", _summaryData['averageOrder'], "Per Order"),
                        _buildMetricCard("Pending Approval", _summaryData['pendingApproval'], "Orders"),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                              hintText:
                              "Search by VoucherNo, Supplier...",
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.circular(8))),
                          onChanged: (value) {
                            _searchVouchers(value);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadPurchasesData();
                        },
                      ),
                    ]),
                    const SizedBox(height: 16),
                    const Text("Stock Receiving Vouchers",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    if (_receivingVouchers.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                            child: Text("No receiving vouchers",
                                style:
                                TextStyle(color: Colors.grey))),
                      )
                    else
                      Column(
                          children: _receivingVouchers
                              .map<Widget>((voucher) =>
                              _buildVoucherRow(voucher))
                              .toList())
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}