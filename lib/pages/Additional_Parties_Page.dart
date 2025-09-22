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
import 'dashboard_page.dart';
import 'Additional_Parties_Page.dart'; // Import itself for navigation consistency

class AdditionalPartiesPage extends StatefulWidget {
  final LoginData loginData;
  const AdditionalPartiesPage({super.key, required this.loginData});
  @override
  State<AdditionalPartiesPage> createState() => _AdditionalPartiesPageState();
}

class _AdditionalPartiesPageState extends State<AdditionalPartiesPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<dynamic> _parties = [];
  String _errorMessage = '';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadAdditionalParties();
  }

  Future<void> _loadAdditionalParties() async {
    setState(() {
      _loading = true;
      _errorMessage = '';
    });
    try {
      final response = await http.get(
        Uri.parse('http://196.189.188.231:7002/api/AdditionalParties'),
        headers: {
          'Authorization': 'Bearer ${widget.loginData.token!}',
          'Content-Type': 'application/json',
          'accept': 'text/plain',
        },
      );
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('API Response: $responseData');
        List<dynamic> extractedParties = [];
        if (responseData is List) {
          extractedParties = responseData;
        } else if (responseData is Map) {
          final Map<String, dynamic> responseMap = Map<String, dynamic>.from(responseData);
          if (responseMap.containsKey('data') && responseMap['data'] is List) {
            extractedParties = responseMap['data'];
          }
          else if (responseMap.containsKey('items') && responseMap['items'] is List) {
            extractedParties = responseMap['items'];
          }
          else if (responseMap.containsKey('results') && responseMap['results'] is List) {
            extractedParties = responseMap['results'];
          }
          else if (responseMap.containsKey('parties') && responseMap['parties'] is List) {
            extractedParties = responseMap['parties'];
          }
          else if (responseMap.containsKey('additionalParties') && responseMap['additionalParties'] is List) {
            extractedParties = responseMap['additionalParties'];
          }
          else if (responseMap.containsKey('content') && responseMap['content'] is List) {
            extractedParties = responseMap['content'];
          }
          else {
            for (var key in responseMap.keys) {
              if (responseMap[key] is List) {
                extractedParties = responseMap[key];
                break;
              }
            }
          }
        }
        if (extractedParties.isNotEmpty) {
          print('First party structure: ${extractedParties[0]}');
        }
        setState(() {
          _parties = extractedParties;
          _loading = false;
        });
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please check your authentication token');
      } else {
        throw Exception('Failed to load additional parties: Status code ${response.statusCode}');
      }
    } catch (e) {
      print('Additional parties loading failed: $e');
      setState(() {
        _errorMessage = 'Failed to load data: $e. Pull down to refresh.';
        _loading = false;
        _parties = [];
      });
    }
  }

  List<dynamic> get _filteredParties {
    if (_searchQuery.isEmpty) return _parties;
    return _parties.where((party) {
      final Map<String, dynamic> partyMap = _convertToPartyMap(party);
      final name = partyMap['additionalPartyName']?.toString().toLowerCase() ?? '';
      final type = partyMap['additionalPartyType']?.toString().toLowerCase() ?? '';
      final code = partyMap['code']?.toString().toLowerCase() ?? '';
      final accountNo = partyMap['additionalPartyAccountNo']?.toString().toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      return name.contains(query) ||
          type.contains(query) ||
          code.contains(query) ||
          accountNo.contains(query);
    }).toList();
  }

  Map<String, dynamic> _convertToPartyMap(dynamic party) {
    if (party is Map<String, dynamic>) {
      return party;
    } else if (party is Map) {
      return Map<String, dynamic>.from(party);
    } else {
      return {};
    }
  }

  Widget _buildPartyCard(dynamic party, int index) {
    final Map<String, dynamic> partyMap = _convertToPartyMap(party);
    final code = partyMap['code']?.toString() ?? 'No Code';
    final name = partyMap['additionalPartyName']?.toString() ?? 'Unnamed';
    final type = partyMap['additionalPartyType']?.toString() ?? 'Unknown';
    final accountNo = partyMap['additionalPartyAccountNo']?.toString() ?? 'N/A';
    final status = partyMap['state']?.toString() ?? 'Unknown';
    final initialBalance = partyMap['additionalPartyOpeningBalance'];
    final currentBalance = partyMap['additionalPartyCurrentBalance'];
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    code,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status == 'true' ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDataRow('Name', name),
            _buildDataRow('Type', type),
            _buildDataRow('Account No', accountNo),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Initial Balance',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _formatCurrency(initialBalance),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Balance',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _formatCurrency(currentBalance),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _getBalanceColor(currentBalance),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.visibility, size: 20),
                  onPressed: () => _showPartyDetails(partyMap),
                  tooltip: 'View Details',
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () {
                    // Edit action
                  },
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  onPressed: () {
                    // Delete action
                  },
                  tooltip: 'Delete',
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return '\$0.00';
    try {
      final numValue = value is num ? value : double.tryParse(value.toString()) ?? 0;
      return '\$${numValue.toStringAsFixed(2)}';
    } catch (e) {
      return value.toString();
    }
  }

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.blue;
    if (status.toLowerCase() == 'true') {
      return Colors.green;
    } else {
      return Colors.grey;
    }
  }

  Color _getBalanceColor(dynamic balance) {
    try {
      final numValue = balance is num ? balance : double.tryParse(balance.toString()) ?? 0;
      if (numValue > 0) return Colors.green;
      if (numValue < 0) return Colors.red;
      return Colors.black;
    } catch (e) {
      return Colors.black;
    }
  }

  void _showPartyDetails(Map<String, dynamic> party) {
    final code = party['code']?.toString() ?? 'N/A';
    final name = party['additionalPartyName']?.toString() ?? 'Unknown';
    final type = party['additionalPartyType']?.toString() ?? 'Unknown';
    final status = party['state']?.toString() ?? 'Unknown';
    final accountNo = party['additionalPartyAccountNo']?.toString() ?? 'N/A';
    final initialBalance = party['additionalPartyOpeningBalance'];
    final currentBalance = party['additionalPartyCurrentBalance'];
    final createdDate = party['createdDate']?.toString() ?? 'N/A';
    final updatedDate = party['updatedDate']?.toString() ?? 'N/A';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Code', code),
            _buildDetailRow('Name', name),
            _buildDetailRow('Type', type),
            _buildDetailRow('Status', status == 'true' ? 'Active' : 'Inactive'),
            _buildDetailRow('Account No', accountNo),
            _buildDetailRow('Initial Balance', _formatCurrency(initialBalance)),
            _buildDetailRow('Current Balance', _formatCurrency(currentBalance)),
            _buildDetailRow('Created Date', createdDate),
            _buildDetailRow('Updated Date', updatedDate),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  // View transactions functionality
                },
                child: const Text('View Transactions'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value.isEmpty ? 'N/A' : value),
          ),
        ],
      ),
    );
  }

  // Helper method to get user initials (copied from DashboardPage)
  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return "U";
    final parts = name.trim().split(" ");
    if (parts.length == 1) {
      return parts[0].substring(0, 2).toUpperCase();
    } else {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
  }

  // Logout function (copied from DashboardPage)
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

  @override
  Widget build(BuildContext context) {
    final d = widget.loginData; // Alias for cleaner code

    return Scaffold(
      // --- IDENTICAL SIDEBAR DRAWER ---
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
                Navigator.pop(context);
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
              selected: true, // Highlights the current page
              selectedTileColor: Colors.blue.withOpacity(0.2),
              onTap: () {
                Navigator.pop(context);
                // Since we're already on this page, we don't need to push a new route.
                // We just close the drawer.
              },
            ),
          ],
        ),
      ),

      // --- IDENTICAL CUSTOM HEADER ---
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

            // --- MAIN CONTENT ---
            Expanded(
              child: Column(
                children: [
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search by name, code, type...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                  // Error Message
                  if (_errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        _errorMessage,
                        style: TextStyle(
                          color: Colors.orange[700],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  // Results count
                  if (_parties.isNotEmpty && _searchQuery.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${_filteredParties.length} result(s) found',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  // Loading Indicator
                  if (_loading)
                    const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_parties.isEmpty)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                              'No additional parties found',
                              style: TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _loadAdditionalParties,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                  // Parties List
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadAdditionalParties,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: _filteredParties.length,
                          itemBuilder: (context, index) {
                            return _buildPartyCard(_filteredParties[index], index);
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Keep the existing FAB
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add new party screen
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}