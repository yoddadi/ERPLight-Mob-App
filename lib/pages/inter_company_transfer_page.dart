import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class InterCompanyTransferPage extends StatefulWidget {
  final String token;
  const InterCompanyTransferPage({Key? key, required this.token}) : super(key: key);

  @override
  State<InterCompanyTransferPage> createState() => _InterCompanyTransferPageState();
}

class _InterCompanyTransferPageState extends State<InterCompanyTransferPage> {
  Map<String, String> headers = {};
  bool loading = true;
  String error = "";

  @override
  void initState() {
    super.initState();
    fetchHeaders();
  }

  Future<void> fetchHeaders() async {
    try {
      final url = Uri.parse("http://196.189.188.231:7004/api/InternalStockTransferGRMToProduction");

      final response = await http.get(url, headers: {
        "Authorization": "Bearer ${widget.token}",
        "Accept": "application/json",
      });

      setState(() {
        headers = response.headers;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = "Failed to load headers: $e";
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inter-Company Transfer")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error.isNotEmpty
          ? Center(child: Text(error, style: const TextStyle(color: Colors.red)))
          : ListView(
        padding: const EdgeInsets.all(16),
        children: headers.entries
            .map((e) => ListTile(
          title: Text(e.key),
          subtitle: Text(e.value),
        ))
            .toList(),
      ),
    );
  }
}
