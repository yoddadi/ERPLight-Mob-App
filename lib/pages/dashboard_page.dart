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
import 'Supplier_Management_Page.dart';
import 'Additional_Parties_Page.dart';
import 'stock_adjustment_page.dart';


class DashboardPage extends StatefulWidget {
  final LoginData loginData;
  const DashboardPage({super.key, required this.loginData});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ApiService _apiService = ApiService();
  bool _busy = false;
  bool _loading = true;
  Map<String, dynamic>? _dashboardData;
  String _errorMessage = '';

  // Fallback data in case API fails
  final Map<String, dynamic> _fallbackData = {
    'todayRevenue': 12548.0,
    'revenuePercentage': 12,
    'operatingOrders': 24,
    'ordersPercentage': -3,
    'lowStockItems': 8,
    'overdueAmount': 12450.0,
    'overdueCount': 12,
    'topProducts': [
      {'name': 'Wireless Headphones X5', 'quantity': 45},
      {'name': 'Ultra HD Monitor 27"', 'quantity': 32},
      {'name': 'Mechanical Keyboard Pro', 'quantity': 28},
      {'name': 'Smart Watch Series 6', 'quantity': 22},
    ],
    'urgentAlerts': [
      {'product': 'Wireless Headphones X5', 'stock': 12},
      {'product': 'Mechanical Keyboard Pro', 'stock': 8},
      {'product': 'Ultra HD Monitor 27"', 'stock': 22},
    ]
  };

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  // SIMPLIFIED VERSION - Without URL testing
  Future<void> _loadDashboardData() async {
    setState(() {
      _loading = true;
      _errorMessage = '';
    });

    try {
      // Define a date range for the report (e.g., last 30 days)
      final toDate = DateTime.now();
      final fromDate = toDate.subtract(const Duration(days: 30));

      // Call the CORRECT API endpoint with required parameters
      final report = await _apiService.getDashboardReport(
        widget.loginData.token!,
        widget.loginData.companyID!,
        fromDate,
        toDate,
        limit: 10,
      );

      setState(() {
        _dashboardData = report;
        _loading = false;
      });

    } catch (e) {
      print('Dashboard loading failed: $e');
      setState(() {
        _errorMessage = 'API Error: $e. Using demo data.';
        _dashboardData = _fallbackData;
        _loading = false;
      });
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

  Widget _buildMetricCard(String title, String value, String subtitle, bool isPositive, {bool attention = false}) {
    return SizedBox(
      width: 160,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: attention
                      ? Colors.orange.withOpacity(0.1)
                      : (isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!attention) Icon(
                      isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 12,
                      color: isPositive ? Colors.green : Colors.red,
                    ),
                    if (!attention) const SizedBox(width: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: attention
                            ? Colors.orange
                            : (isPositive ? Colors.green : Colors.red),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ADD THE MISSING METHODS HERE:
  Widget _buildAlertCard(String title, String message, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductItem(String name, String units) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.inventory, color: Colors.blue, size: 20),
      ),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      trailing: Text(
        '$units units',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  // Helper methods to extract data from API response
  String _getTodayRevenue() {
    if (_dashboardData == null) return "\$0";
    final revenue = _dashboardData!['todayRevenue'] ?? 0;
    return "\$${revenue.toStringAsFixed(2)}";
  }

  String _getRevenuePercentage() {
    if (_dashboardData == null) return "0%";
    return "${_dashboardData!['revenuePercentage'] ?? 0}%";
  }

  bool _getRevenueTrend() {
    if (_dashboardData == null) return true;
    final percentage = _dashboardData!['revenuePercentage'] ?? 0;
    return percentage >= 0;
  }

  int _getOperatingOrders() {
    if (_dashboardData == null) return 0;
    return _dashboardData!['operatingOrders'] ?? 0;
  }

  String _getOrdersPercentage() {
    if (_dashboardData == null) return "0%";
    final percentage = _dashboardData!['ordersPercentage'] ?? 0;
    return "${percentage.abs()}%";
  }

  bool _getOrdersTrend() {
    if (_dashboardData == null) return false;
    final percentage = _dashboardData!['ordersPercentage'] ?? 0;
    return percentage >= 0;
  }

  int _getLowStockItems() {
    if (_dashboardData == null) return 0;
    return _dashboardData!['lowStockItems'] ?? 0;
  }

  double _getOverdueAmount() {
    if (_dashboardData == null) return 0;
    return _dashboardData!['overdueAmount'] ?? 0;
  }

  int _getOverdueCount() {
    if (_dashboardData == null) return 0;
    return _dashboardData!['overdueCount'] ?? 0;
  }

  List<dynamic> _getTopProducts() {
    if (_dashboardData == null) return [];
    return _dashboardData!['topProducts'] ?? [];
  }

  List<dynamic> _getUrgentAlerts() {
    if (_dashboardData == null) return [];
    return _dashboardData!['urgentAlerts'] ?? [];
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
              onTap: () => Navigator.pop(context),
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
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Stock Adjustment'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StockAdjustmentPage(loginData: widget.loginData),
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

            // Dashboard Body
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                onRefresh: _loadDashboardData,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          _errorMessage,
                          style: TextStyle(
                            color: Colors.orange[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),

                    // Welcome and Date
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Welcome, ${d.fullName ?? "User"}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Key Metrics
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildMetricCard(
                          "Today's Revenue",
                          _getTodayRevenue(),
                          _getRevenuePercentage(),
                          _getRevenueTrend(),
                        ),
                        _buildMetricCard(
                          "Operating Orders",
                          _getOperatingOrders().toString(),
                          _getOrdersPercentage(),
                          _getOrdersTrend(),
                        ),
                        _buildMetricCard(
                          "Low Stock Items",
                          _getLowStockItems().toString(),
                          "Attention needed",
                          false,
                          attention: true,
                        ),
                        _buildMetricCard(
                          "Overdue Payments",
                          "\$${_getOverdueAmount().toStringAsFixed(0)}",
                          "${_getOverdueCount()} invoices",
                          false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Overview Categories
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCategoryChip("Overview", Icons.dashboard),
                          _buildCategoryChip("Sales", Icons.shopping_cart),
                          _buildCategoryChip("Purchasing", Icons.shopping_bag),
                          _buildCategoryChip("Inventory", Icons.inventory),
                          _buildCategoryChip("Financials", Icons.attach_money),
                          _buildCategoryChip("Production", Icons.build),
                          _buildCategoryChip("HR / Admin", Icons.person),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Main Content Area
                    Column(
                      children: [
                        // Revenue Trend Chart
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Revenue Trend",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  height: 150,
                                  alignment: Alignment.center,
                                  child: const Text("Monthly Sales Chart will be implemented here"),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Two-column layout for Products and Alerts
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Products
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Top Products",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        children: _getTopProducts().isEmpty
                                            ? [const Text("No data available")]
                                            : _getTopProducts().take(4).map((product) =>
                                            _buildProductItem(
                                                product['name'] ?? "Unknown Product",
                                                product['quantity']?.toString() ?? "0"
                                            )).toList(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Urgent Alerts
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Urgent Alerts",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        children: _getUrgentAlerts().isEmpty
                                            ? [const Text("No urgent alerts")]
                                            : _getUrgentAlerts().take(3).map((alert) =>
                                            _buildAlertCard(
                                              alert['product'] ?? "Product",
                                              "Only ${alert['stock']} units left",
                                              Colors.red,
                                            )).toList(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Overdue Payments
                                  if (_getOverdueCount() > 0) ...[
                                    const Text(
                                      "Overdue Payments",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildAlertCard(
                                      "Payment Due",
                                      "\$${_getOverdueAmount().toStringAsFixed(0)} - ${_getOverdueCount()} invoices",
                                      Colors.red,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Chip(
        avatar: Icon(icon, size: 16),
        label: Text(title),
        backgroundColor: Colors.blue.withOpacity(0.1),
      ),
    );
  }
}