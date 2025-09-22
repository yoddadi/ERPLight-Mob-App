import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/material.dart';
import '../models/login_response.dart';
import 'material_registration_screen.dart';
import '../pages/login_page.dart';
import '../widgets/edit_material_dialog.dart';
import '../pages/users_page.dart';
import '../screens/employee_list_screen.dart';
import '../pages/purchasemanagementpage.dart';
import '../screens/sales_management_screen.dart';
import '../pages/dashboard_page.dart'; // Add this import
import '../pages/collection_transaction_page.dart';
import '../pages/disbursement_transaction_page.dart';
import '../pages/stock_transfer_page.dart';
import '../pages/Customer_Management_page.dart';
import '../pages/Supplier_Management_Page.dart';
import '../pages/Additional_Parties_Page.dart';

class MaterialsManagementScreen extends StatefulWidget {
  final LoginData loginData;

  const MaterialsManagementScreen({super.key, required this.loginData});

  @override
  State<MaterialsManagementScreen> createState() => _MaterialsManagementScreenState();
}

class _MaterialsManagementScreenState extends State<MaterialsManagementScreen> {
  TextEditingController searchController = TextEditingController();
  List<MaterialModel> materials = [];
  List<MaterialModel> filteredMaterials = [];
  bool isLoading = true;
  bool _busy = false;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadMaterials();
    searchController.addListener(_filterMaterials);
  }

  Future<void> _loadMaterials() async {
    setState(() {
      isLoading = true;
    });

    try {
      final materialsList = await apiService.getMaterials();
      setState(() {
        materials = materialsList;
        filteredMaterials = materialsList;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load materials: $e')),
      );
    }
  }

  void _filterMaterials() {
    final query = searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredMaterials = materials;
      } else {
        filteredMaterials = materials.where((material) {
          return material.name.toLowerCase().contains(query) ||
              material.code.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  Future<void> _deleteMaterial(String materialId) async {
    try {
      final success = await apiService.deleteMaterial(materialId);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Material deleted successfully')),
        );
        _loadMaterials();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete material')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting material: $e')),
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
                CircleAvatar(
                  radius: 28,
                  child: Text(
                    _getInitials(widget.loginData.fullName),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.loginData.fullName ?? "User",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.loginData.companyName ?? "Company",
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
            onTap: () => Navigator.pop(context),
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
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                widget.loginData.companyName ?? "Company",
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
                _getInitials(widget.loginData.fullName),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name or code...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
            ),

            // Materials List
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredMaterials.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.inventory, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      'No Materials Found',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      searchController.text.isEmpty
                          ? 'Add your first material by tapping the + button'
                          : 'No materials match your search',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: filteredMaterials.length,
                itemBuilder: (context, index) {
                  final material = filteredMaterials[index];
                  return MaterialCard(
                    material: material,
                    onEdit: _showEditMaterialDialog,
                    onDelete: _showDeleteDialog,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MaterialRegistrationScreen(loginData: widget.loginData),
            ),
          ).then((value) {
            if (value == true) {
              _loadMaterials();
            }
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showEditMaterialDialog(MaterialModel material) {
    showDialog(
      context: context,
      builder: (context) => EditMaterialDialog(
        material: material,
        token: widget.loginData.token ?? "",
        onMaterialUpdated: () {
          _loadMaterials();
        },
      ),
    );
  }

  void _showDeleteDialog(MaterialModel material) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Material'),
          content: Text('Are you sure you want to delete ${material.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteMaterial(material.id);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class MaterialCard extends StatelessWidget {
  final MaterialModel material;
  final Function(MaterialModel) onEdit;
  final Function(MaterialModel) onDelete;

  const MaterialCard({
    Key? key,
    required this.material,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    material.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => onEdit(material),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                      onPressed: () => onDelete(material),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Code: ${material.code}', style: const TextStyle(color: Colors.grey)),
            Text('Type: ${material.type}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildInfoItem('MoU', material.mou),
                _buildInfoItem('Initial Qty', material.initialQty.toString()),
                _buildInfoItem('Current Qty', material.currentQty.toString()),
                _buildInfoItem('Unit Cost', '\$${material.unitCost.toStringAsFixed(2)}'),
                _buildInfoItem('WAC', '\$${material.wac.toStringAsFixed(2)}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}