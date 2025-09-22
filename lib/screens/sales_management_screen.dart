import 'package:flutter/material.dart';
import '../models/login_response.dart';
import '../models/sales_voucher.dart';
import '../services/sales_service.dart';
import '../pages/dashboard_page.dart';
import '../pages/users_page.dart';
import 'materials_management_screen.dart';
import 'employee_list_screen.dart';
import '../pages/purchasemanagementpage.dart';
import '../pages/login_page.dart';
import '../pages/collection_transaction_page.dart';
import '../pages/disbursement_transaction_page.dart';
import '../pages/stock_transfer_page.dart';
import '../pages/Customer_Management_page.dart';
import '../pages/Supplier_Management_Page.dart';
import '../pages/Additional_Parties_Page.dart';

class SalesManagementScreen extends StatefulWidget {
  final LoginData loginData;
  const SalesManagementScreen({super.key, required this.loginData});

  @override
  State<SalesManagementScreen> createState() => _SalesManagementScreenState();
}

class _SalesManagementScreenState extends State<SalesManagementScreen> {
  final SalesService _salesService = SalesService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _isLoading = true;
  String _errorMessage = '';
  List<SalesVoucher> _vouchers = [];
  List<SalesVoucher> _filteredVouchers = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadSalesVouchers();
  }

  Future<bool> _validateToken() async {
    if (widget.loginData.token == null || widget.loginData.token!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication token is missing'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
    return true;
  }

  Future<void> _loadSalesVouchers() async {
    final isValidToken = await _validateToken();
    if (!isValidToken) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Authentication token is invalid or missing';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final result = await _salesService.getSalesVouchers(
        widget.loginData.token!,
        pageNumber: 1,
        pageSize: 50,
      );

      setState(() {
        _vouchers = result.vouchers;
        _filteredVouchers = result.vouchers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _vouchers = [];
        _filteredVouchers = [];
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load vouchers: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleSearch(String query) {
    setState(() {
      _searchQuery = query;
      _filteredVouchers = query.isEmpty
          ? _vouchers
          : _vouchers
          .where((v) => v.voucherNo.toLowerCase().contains(query.toLowerCase()))
          .toList();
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
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Logout")),
        ],
      ),
    );

    if (confirm != true) return;
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
    );
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return "U";
    final parts = name.trim().split(" ");
    return parts.length == 1
        ? parts[0].substring(0, 2).toUpperCase()
        : (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String _formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
    )}';
  }

  String _calculateTotalSales() {
    if (_vouchers.isEmpty) return '\$0.00';
    final now = DateTime.now();
    final monthlyVouchers = _vouchers
        .where((v) => v.voucherDate.month == now.month && v.voucherDate.year == now.year)
        .toList();
    if (monthlyVouchers.isEmpty) return '\$0.00';
    return _formatCurrency(monthlyVouchers.fold(0.0, (sum, v) => sum + v.totalPrice));
  }

  String _calculateTotalSalesValue() => _vouchers.isEmpty ? '\$0.00' : _formatCurrency(_vouchers.fold(0.0, (sum, v) => sum + v.totalPrice));
  String _calculateAverageOrderValue() => _vouchers.isEmpty ? '\$0.00' : _formatCurrency(_vouchers.fold(0.0, (sum, v) => sum + v.totalPrice) / _vouchers.length);
  int _countPendingApprovals() => _vouchers.where((v) => v.currentStatus == 0).length;

  Widget _buildStatusChip(int status) {
    final Map<int, Map<String, dynamic>> statusMap = {
      0: {'text': 'PENDING', 'color': Colors.orange},
      1: {'text': 'APPROVED', 'color': Colors.green},
      2: {'text': 'CANCELLED', 'color': Colors.red},
    };
    final s = statusMap[status] ?? {'text': 'UNKNOWN', 'color': Colors.grey};
    return Chip(
      label: Text(s['text'], style: const TextStyle(color: Colors.white)),
      backgroundColor: s['color'],
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
  String _getSalesTypeText(int type) => type == 0 ? 'Regular' : 'Special';
  String _getStatusText(int status) => status == 0 ? 'PENDING' : status == 1 ? 'APPROVED' : status == 2 ? 'CANCELLED' : 'UNKNOWN';

  void _viewVoucherDetails(SalesVoucher v) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Voucher Details: ${v.voucherNo}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Customer: ${v.customerName ?? '-'}'),
              Text('Date: ${_formatDate(v.voucherDate)}'),
              Text('Product: ${v.finishedGoodName}'),
              Text('Quantity: ${v.quantity}'),
              Text('Unit Price: ${_formatCurrency(v.unitPrice)}'),
              Text('Total: ${_formatCurrency(v.totalPrice)}'),
              Text('Status: ${_getStatusText(v.currentStatus)}'),
              Text('Created By: ${v.creatorName}'),
              if (v.approverName.isNotEmpty) Text('Approved By: ${v.approverName}'),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  Future<void> _updateVoucherStatus(SalesVoucher v, int status) async {
    try {
      setState(() => _isLoading = true);
      await _salesService.updateSalesStatus(widget.loginData.token!, v.salesID, widget.loginData.userID!, status);
      await _loadSalesVouchers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(status == 1 ? 'Voucher approved' : 'Voucher rejected'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildMetricCard(String title, String value, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSalesThisMonth = _calculateTotalSales();
    final totalSalesValue = _calculateTotalSalesValue();
    final avgOrder = _calculateAverageOrderValue();
    final pending = _countPendingApprovals();

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage.isNotEmpty
                  ? Center(child: Text(_errorMessage))
                  : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMetricsGrid(totalSalesThisMonth, totalSalesValue, avgOrder, pending),

                    const SizedBox(height: 16),
                    _buildSearchRow(),
                    const SizedBox(height: 16),
                    _buildVouchersTable(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(String totalSalesThisMonth, String totalSalesValue, String avgOrder, int pending) {
    final cards = [
      _buildMetricCard('Total Sales This Month', totalSalesThisMonth, Colors.blue),
      _buildMetricCard('Total Sales Value', totalSalesValue, Colors.green),
      _buildMetricCard('Average Order Value', avgOrder, Colors.orange),
      _buildMetricCard('Pending Approval', pending.toString(), Colors.red),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // 2x2 grid layout
        return GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cards,
        );
      },
    );
  }


  Widget _buildSearchRow() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        SizedBox(
          width: 240,
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search by VoucherNo...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onChanged: _handleSearch,
          ),
        ),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              _searchQuery = '';
              _filteredVouchers = _vouchers;
            });
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Reset'),
        ),
      ],
    );
  }

  Widget _buildVouchersTable() {
    if (_filteredVouchers.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text('No sales vouchers found', style: TextStyle(color: Colors.grey))));

    return Card(
      elevation: 2,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Voucher No.')),
              DataColumn(label: Text('Date')),
              DataColumn(label: Text('Sales Type')),
              DataColumn(label: Text('Customer')),
              DataColumn(label: Text('Total Amount')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Created By')),
              DataColumn(label: Text('Approved By')),
              DataColumn(label: Text('Actions')),
            ],
            rows: _filteredVouchers.map((v) {
              return DataRow(cells: [
                DataCell(Text(v.voucherNo)),
                DataCell(Text(_formatDate(v.voucherDate))),
                DataCell(Text(_getSalesTypeText(v.salesType))),
                DataCell(Text(v.customerName ?? '-')),
                DataCell(Text(_formatCurrency(v.totalPrice))),
                DataCell(_buildStatusChip(v.currentStatus)),
                DataCell(Text(v.creatorName)),
                DataCell(Text(v.approverName.isNotEmpty ? v.approverName : '-')),
                DataCell(Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.visibility, size: 18), onPressed: () => _viewVoucherDetails(v)),
                    if (v.currentStatus == 0)
                      IconButton(icon: const Icon(Icons.check, size: 18, color: Colors.green), onPressed: () => _updateVoucherStatus(v, 1)),
                    if (v.currentStatus == 0)
                      IconButton(icon: const Icon(Icons.close, size: 18, color: Colors.red), onPressed: () => _updateVoucherStatus(v, 2)),
                  ],
                )),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.blue),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(radius: 28, child: Text(_getInitials(widget.loginData.fullName))),
                const SizedBox(height: 8),
                Text(widget.loginData.fullName ?? "User", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(widget.loginData.companyName ?? "Company", style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Dashboard'),
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardPage(loginData: widget.loginData))),
          ),
          ListTile(
            leading: const Icon(Icons.people_alt_outlined),
            title: const Text('Users'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UsersPage(loginData: widget.loginData))),
          ),
          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text('Materials'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MaterialsManagementScreen(loginData: widget.loginData))),
          ),
          ListTile(
            leading: const Icon(Icons.people_alt_outlined),
            title: const Text('Employees'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeeListScreen(loginData: widget.loginData))),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text('Purchases'),
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PurchasesManagementPage(loginData: widget.loginData))),
          ),
          ListTile(
            leading: const Icon(Icons.sell, color: Colors.blue),
            title: const Text('Sales'),
            onTap: () {},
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
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.blue,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Builder(
                builder: (ctx) => IconButton(icon: const Icon(Icons.menu, color: Colors.white), onPressed: () => Scaffold.of(ctx).openDrawer()),
              ),
              const SizedBox(width: 8),
              Text(widget.loginData.companyName ?? "Company", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(_getInitials(widget.loginData.fullName), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
            ),
            onSelected: (value) {
              switch (value) {
                case 'logout':
                  _logout();
                  break;
                case 'profile':
                // Handle profile action
                  break;
                case 'update_account':
                // Handle update account action
                  break;
                case 'settings':
                // Handle settings action
                  break;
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
    );
  }
}