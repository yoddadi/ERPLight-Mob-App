// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';
import 'services/api_service.dart';
import 'models/login_response.dart';
import 'screens/materials_management_screen.dart';
import 'screens/material_registration_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize API service and load token
  final apiService = ApiService();
  await apiService.loadToken();

  runApp(const KayaApp());
}

class KayaApp extends StatelessWidget {
  const KayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kaya Inventory',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const StartupGate(),
      debugShowCheckedModeBanner: false,
      // Remove the routes section since we can't pass loginData through named routes
      // We'll use MaterialPageRoute instead to pass the loginData
    );
  }
}

class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  Future<LoginData?>? _future;

  @override
  void initState() {
    super.initState();
    _future = _loadSession();
  }

  Future<LoginData?> _loadSession() async {
    final api = ApiService();
    await api.loadToken();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) return null;

    // Restore lightweight user info for dashboard
    return LoginData(
      userID: prefs.getString('userID'),
      fullName: prefs.getString('fullName'),
      email: prefs.getString('email'),
      role: prefs.getString('role'),
      isOwner: prefs.getBool('isOwner'),
      isSuperAdmin: prefs.getBool('isSuperAdmin'),
      token: token,
      companyID: prefs.getString('companyID'),
      companyName: prefs.getString('companyName'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LoginData?>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return const LoginPage();
        }
        final data = snapshot.data;
        if (data == null) return const LoginPage();
        return DashboardPage(loginData: data);
      },
    );
  }
}