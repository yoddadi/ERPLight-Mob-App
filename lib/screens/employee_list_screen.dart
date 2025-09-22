import 'package:flutter/material.dart';
import '../models/employee_model.dart';
import '../services/employee_service.dart';
import '../models/login_response.dart';
import '../screens/materials_management_screen.dart';
import '../pages/users_page.dart';
import '../pages/dashboard_page.dart';
import '../services/api_service.dart';
import '../pages/login_page.dart';
import '../pages/purchasemanagementpage.dart';
import '../screens/sales_management_screen.dart';
import '../pages/collection_transaction_page.dart';
import '../pages/disbursement_transaction_page.dart';
import '../pages/stock_transfer_page.dart';
import '../pages/Customer_Management_page.dart';
import '../pages/Supplier_Management_Page.dart';
import '../pages/Additional_Parties_Page.dart';
import 'add_employee_screen.dart';

class EmployeeListScreen extends StatefulWidget {
  final LoginData loginData;

  const EmployeeListScreen({super.key, required this.loginData});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  List<Employee> employees = [];
  List<Employee> filteredEmployees = []; // for search
  bool isLoading = true;
  String errorMessage = '';
  int activeEmployees = 0;
  int totalEmployees = 0;
  bool _busy = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final employeeList = await EmployeeService.getEmployees(widget.loginData.token!);
      setState(() {
        employees = employeeList;
        filteredEmployees = employeeList;
        totalEmployees = employeeList.length;
        activeEmployees = employeeList.where((e) => e.employmentStatus == 'Active').length;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load employees: $e';
        isLoading = false;
      });
    }
  }

  void _filterEmployees(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredEmployees = employees;
      } else {
        filteredEmployees = employees.where((e) {
          final q = query.toLowerCase();
          return e.fullName.toLowerCase().contains(q) ||
              e.emailAddress.toLowerCase().contains(q) ||
              e.jobTitle.toLowerCase().contains(q) ||
              e.companyName.toLowerCase().contains(q);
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

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
  void _showAddEmployeeDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEmployeeScreen(loginData: widget.loginData),
      ),
    ).then((value) {
      if (value == true) {
        // Refresh the employee list if an employee was added
        _loadEmployees();
      }
    });
  }

  /// ---------- MOBILE CARD ----------
  Widget _buildEmployeeCard(Employee employee) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              employee.fullName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(employee.emailAddress),
            const SizedBox(height: 4),
            Text(employee.jobTitle),
            const SizedBox(height: 4),
            Text('Company: ${employee.companyName}'),
            const SizedBox(height: 4),
            Chip(
              label: Text(
                employee.employmentStatus,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: employee.employmentStatus == 'Active' ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 4),
            Text('Hire Date: ${_formatDate(employee.hireDate)}'),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () {
                  _showEmployeeDetails(employee);
                },
                child: const Text('View →'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ---------- WEB/TABLET ROW ----------
  Widget _buildEmployeeListRow(Employee employee) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(employee.fullName)),
          Expanded(flex: 2, child: Text(employee.emailAddress)),
          Expanded(child: Text(employee.jobTitle)),
          Expanded(child: Text(employee.companyName)),
          Expanded(
            child: Chip(
              label: Text(
                employee.employmentStatus,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor: employee.employmentStatus == 'Active' ? Colors.green : Colors.orange,
              padding: const EdgeInsets.all(2),
            ),
          ),
          Expanded(child: Text(_formatDate(employee.hireDate))),
          Expanded(
            child: TextButton(
              onPressed: () {
                _showEmployeeDetails(employee);
              },
              child: const Text('View →'),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------- RESPONSIVE ----------
  Widget _buildResponsiveEmployee(Employee employee) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 600) {
      return _buildEmployeeCard(employee);
    } else {
      return _buildEmployeeListRow(employee);
    }
  }

  void _showEmployeeDetails(Employee employee) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(employee.fullName),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email: ${employee.emailAddress}'),
                Text('Job Title: ${employee.jobTitle}'),
                Text('Company: ${employee.companyName}'),
                Text('Status: ${employee.employmentStatus}'),
                Text('Hire Date: ${_formatDate(employee.hireDate)}'),
                if (employee.phoneNumber.isNotEmpty) Text('Phone: ${employee.phoneNumber}'),
                if (employee.address.isNotEmpty) Text('Address: ${employee.address}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  /// ---------- SEARCH BAR ----------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SizedBox(
        height: 40,
        child: TextField(
          controller: _searchController,
          onChanged: _filterEmployees,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search, size: 18),
            hintText: 'Search employees...',
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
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

            // Employee Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.grey[100],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Employees',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Total Employees'),
                            const SizedBox(width: 16),
                            const Text('Active'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(totalEmployees.toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(width: 32),
                            Text(activeEmployees.toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Inactive/On Leave'),
                            const SizedBox(width: 16),
                            const Text('Export Data'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text((totalEmployees - activeEmployees).toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(width: 32),
                            TextButton(
                              onPressed: _showAddEmployeeDialog,
                              child: const Text('Add Employee'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Companies: ${widget.loginData.companyName != null ? 1 : 0}'),
                      ],
                    ),
                  ),

                  // Search Bar
                  _buildSearchBar(),

                  // Table Header (only on wide screens)
                  if (isWide)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      color: Colors.grey[300],
                      child: const Row(
                        children: [
                          Expanded(flex: 2, child: Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(child: Text('Job Title', style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(child: Text('Company', style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(child: Text('Hire Date', style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(child: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                      ),
                    ),

                  // Employee List
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : errorMessage.isNotEmpty
                        ? Center(child: Text(errorMessage))
                        : ListView.builder(
                      itemCount: filteredEmployees.length,
                      itemBuilder: (context, index) {
                        final employee = filteredEmployees[index];
                        return _buildResponsiveEmployee(employee);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEmployeeDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
