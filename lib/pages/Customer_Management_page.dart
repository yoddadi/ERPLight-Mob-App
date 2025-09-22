import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/login_response.dart';
import '../pages/login_page.dart';
import '../pages/users_page.dart';
import '../screens/materials_management_screen.dart';
import '../screens/employee_list_screen.dart';
import '../pages/purchasemanagementpage.dart';
import '../screens/sales_management_screen.dart';
import '../pages/collection_transaction_page.dart';
import '../pages/disbursement_transaction_page.dart';
import '../pages/stock_transfer_page.dart';
import '../pages/dashboard_page.dart';
import 'Supplier_Management_Page.dart';
import 'Additional_Parties_Page.dart';

class CustomerPage extends StatefulWidget {
  final String token;
  final LoginData loginData;

  const CustomerPage({Key? key, required this.token, required this.loginData}) : super(key: key);

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class CustomerModel {
  final int id;
  final String code;
  final String name;
  final String type;
  final String accountNo;
  final double openingBalance;
  final double currentBalance;
  final String phone;
  final String email;
  final String address;

  CustomerModel({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.accountNo,
    required this.openingBalance,
    required this.currentBalance,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    // Helper to safely read values
    String _toString(dynamic v) {
      if (v == null) return '';
      if (v is String) return v;
      return v.toString();
    }

    double _toDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      if (v is String) {
        return double.tryParse(v.replaceAll(',', '')) ?? 0.0;
      }
      return 0.0;
    }

    int _toInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    // Extract values with multiple possible field names
    String extractString(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k) && json[k] != null) {
          return _toString(json[k]);
        }
      }
      return '';
    }

    double extractDouble(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k) && json[k] != null) {
          return _toDouble(json[k]);
        }
      }
      return 0.0;
    }

    return CustomerModel(
      id: _toInt(json['id'] ?? json['customerId'] ?? json['customerID'] ?? json['Id']),
      code: extractString(['code', 'customerCode', 'accountCode', 'accountNo', 'ref', 'Code']),
      name: extractString(['name', 'customerName', 'displayName', 'fullName', 'Name', 'CustomerName']),
      type: extractString(['type', 'customerType', 'partyType', 'Type', 'CustomerType']),
      accountNo: extractString(['accountNo', 'accountNumber', 'account', 'AccountNo', 'AccountNumber']),
      openingBalance: extractDouble(['openingBalance', 'opening_amount', 'opening', 'OpeningBalance', 'openingBalance']),
      currentBalance: extractDouble(['currentBalance', 'balance', 'current_balance', 'closingBalance', 'Balance', 'currentBalance']),
      phone: extractString(['phoneNumber', 'phone', 'mobile', 'Phone', 'PhoneNumber', 'Mobile']),
      email: extractString(['email', 'emailAddress', 'Email', 'EmailAddress']),
      address: extractString(['address', 'location', 'Address', 'Location', 'physicalAddress']),
    );
  }
}

class _CustomerPageState extends State<CustomerPage> {
  List<CustomerModel> _customers = [];
  List<CustomerModel> _filtered = [];
  bool _loading = true;
  String _error = '';
  String _search = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final url = Uri.parse('http://196.189.188.231:7004/api/Customer?companyId=${widget.loginData.companyID}');
      final res = await http.get(url, headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Content-Type': 'application/json',
      });

      print('Customer API Status: ${res.statusCode}');
      print('Customer API Response: ${res.body}');

      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        print('Decoded Response Type: ${decoded.runtimeType}');

        List<dynamic> items = [];

        // Handle different response formats
        if (decoded is List) {
          // Direct array response: [ {...}, {...} ]
          items = decoded;
          print('Direct array response with ${items.length} items');
        } else if (decoded is Map<String, dynamic>) {
          // Object response with data property
          if (decoded.containsKey('data')) {
            final data = decoded['data'];
            if (data is List) {
              items = data;
              print('Data array response with ${items.length} items');
            } else if (data is Map && data.containsKey('items') && data['items'] is List) {
              items = data['items'];
              print('Items array response with ${items.length} items');
            } else if (data is Map && data.containsKey('customers') && data['customers'] is List) {
              items = data['customers'];
              print('Customers array response with ${items.length} items');
            } else {
              // Try to extract any list from the data object
              final possibleLists = data is Map ? data.entries.where((e) => e.value is List).toList() : [];
              if (possibleLists.isNotEmpty) {
                items = possibleLists.first.value;
                print('Found list in data: ${possibleLists.first.key} with ${items.length} items');
              }
            }
          } else if (decoded.containsKey('customers') && decoded['customers'] is List) {
            items = decoded['customers'];
            print('Customers array response with ${items.length} items');
          } else if (decoded.containsKey('items') && decoded['items'] is List) {
            items = decoded['items'];
            print('Items array response with ${items.length} items');
          } else {
            // Try to find any list in the response
            final possibleLists = decoded.entries.where((e) => e.value is List).toList();
            if (possibleLists.isNotEmpty) {
              items = possibleLists.first.value;
              print('Found list in response: ${possibleLists.first.key} with ${items.length} items');
            }
          }
        }

        // Debug: Print the first item to see its structure
        if (items.isNotEmpty) {
          print('First item structure: ${items.first}');
        }

        final customers = items.map((e) {
          try {
            if (e is Map<String, dynamic>) {
              return CustomerModel.fromJson(e);
            } else if (e is Map) {
              return CustomerModel.fromJson(Map<String, dynamic>.from(e));
            } else {
              print('Unexpected item type: ${e.runtimeType}');
              return CustomerModel.fromJson({});
            }
          } catch (e) {
            print('Error parsing customer: $e');
            return CustomerModel.fromJson({});
          }
        }).toList();

        setState(() {
          _customers = customers;
          _applyFilter();
          _loading = false;
        });
      } else if (res.statusCode == 204) {
        setState(() {
          _customers = [];
          _filtered = [];
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Server returned ${res.statusCode}: ${res.body}';
          _loading = false;
        });
      }
    } catch (e) {
      print('Load error: $e');
      setState(() {
        _error = 'Failed to load: $e';
        _loading = false;
      });
    }
  }

  void _applyFilter() {
    if (_search.trim().isEmpty) {
      _filtered = List.from(_customers);
    } else {
      final q = _search.toLowerCase();
      _filtered = _customers.where((c) {
        return c.name.toLowerCase().contains(q) ||
            c.code.toLowerCase().contains(q) ||
            c.phone.toLowerCase().contains(q) ||
            c.email.toLowerCase().contains(q);
      }).toList();
    }
  }

  String _fmt(double v) {
    if (v == 0) return '0.00';
    final sign = v < 0 ? '-' : '';
    final n = v.abs().toStringAsFixed(2);
    final parts = n.split('.');
    final intPart = parts[0];
    final dec = parts[1];
    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final pos = intPart.length - i;
      buffer.write(intPart[i]);
      if (pos > 1 && pos % 3 == 1) buffer.write(',');
    }
    return '$sign${buffer.toString()}.$dec';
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
      // Call your logout API if needed
      // await ApiService().logout();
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
    final media = MediaQuery.of(context);
    final width = media.size.width;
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
                Navigator.push(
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
              onTap: () => Navigator.pop(context),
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

            // Customer Content
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: Column(
                  children: [
                    // Top summary + search
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.blue.shade100),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Total Customers', style: TextStyle(color: Colors.black54)),
                                      const SizedBox(height: 6),
                                      Text('${_customers.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.green.shade100),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Total Receivables', style: TextStyle(color: Colors.black54)),
                                      const SizedBox(height: 6),
                                      Text(
                                        _fmt(_customers.fold(0.0, (s, c) => s + c.currentBalance)),
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: 'Search by name, code, phone...',
                                    prefixIcon: const Icon(Icons.search),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                  ),
                                  onChanged: (v) {
                                    setState(() {
                                      _search = v;
                                      _applyFilter();
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () {
                                  // TODO: navigate to Add Customer screen
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('New'),
                                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Expanded(
                      child: _loading
                          ? const Center(child: CircularProgressIndicator())
                          : _error.isNotEmpty
                          ? Center(child: Text('Error: $_error'))
                          : _filtered.isEmpty
                          ? const Center(child: Text('No customers found'))
                          : LayoutBuilder(builder: (context, constraints) {
                        // For small screens use card list, for wide screens use table
                        if (width < 600) {
                          return ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            itemCount: _filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final c = _filtered[index];
                              return Card(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 1,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(c.name.isNotEmpty ? c.name : 'Unknown',
                                                style: const TextStyle(fontWeight: FontWeight.bold)),
                                          ),
                                          Text(c.code.isNotEmpty ? c.code : '', style: const TextStyle(color: Colors.black54)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(child: Text('Account: ${c.accountNo.isNotEmpty ? c.accountNo : '-'}')),
                                          Expanded(child: Text('Type: ${c.type.isNotEmpty ? c.type : '-'}')),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Expanded(child: Text('Phone: ${c.phone.isNotEmpty ? c.phone : '-'}')),
                                          Expanded(child: Text('Email: ${c.email.isNotEmpty ? c.email : '-'}')),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Opening: ${_fmt(c.openingBalance)}', style: const TextStyle(fontSize: 13)),
                                          Text('Current: ${_fmt(c.currentBalance)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          TextButton.icon(
                                            onPressed: () {
                                              _showDetails(c);
                                            },
                                            icon: const Icon(Icons.visibility, size: 18),
                                            label: const Text('View'),
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton.icon(
                                            onPressed: () {
                                              // TODO: implement edit
                                            },
                                            icon: const Icon(Icons.edit, size: 18),
                                            label: const Text('Edit'),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        } else {
                          // Wide screen: data table with horizontal scroll
                          return SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowHeight: 56,
                              dataRowHeight: 56,
                              columns: const [
                                DataColumn(label: Text('Code')),
                                DataColumn(label: Text('Name')),
                                DataColumn(label: Text('Type')),
                                DataColumn(label: Text('Account')),
                                DataColumn(label: Text('Opening')),
                                DataColumn(label: Text('Current')),
                                DataColumn(label: Text('Phone')),
                                DataColumn(label: Text('Email')),
                                DataColumn(label: Text('Actions')),
                              ],
                              rows: _filtered.map((c) {
                                return DataRow(cells: [
                                  DataCell(Text(c.code)),
                                  DataCell(SizedBox(width: 200, child: Text(c.name))),
                                  DataCell(Text(c.type)),
                                  DataCell(Text(c.accountNo)),
                                  DataCell(Text(_fmt(c.openingBalance))),
                                  DataCell(Text(_fmt(c.currentBalance))),
                                  DataCell(Text(c.phone)),
                                  DataCell(Text(c.email)),
                                  DataCell(Row(children: [
                                    IconButton(onPressed: () => _showDetails(c), icon: const Icon(Icons.visibility)),
                                    IconButton(onPressed: () {}, icon: const Icon(Icons.edit)),
                                  ])),
                                ]);
                              }).toList(),
                            ),
                          );
                        }
                      }),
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

  void _showDetails(CustomerModel c) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c.name.isNotEmpty ? c.name : 'Customer'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Code', c.code),
              _detailRow('Account', c.accountNo),
              _detailRow('Type', c.type),
              _detailRow('Phone', c.phone),
              _detailRow('Email', c.email),
              _detailRow('Address', c.address),
              _detailRow('Opening', _fmt(c.openingBalance)),
              _detailRow('Current', _fmt(c.currentBalance)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value.isNotEmpty ? value : '-')),
        ],
      ),
    );
  }
}

// You'll need to add this import and class definition at the top of your file
