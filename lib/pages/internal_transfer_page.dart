import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class InternalTransferPage extends StatefulWidget {
  final String token;
  const InternalTransferPage({Key? key, required this.token}) : super(key: key);

  @override
  State<InternalTransferPage> createState() => _InternalTransferPageState();
}

class InternalStockTransfer {
  final String voucherNo;
  final String voucherDate;
  final String sourceStore;
  final String destinationStore;
  final String itemsTransferred;
  final String createdBy;
  final String approvedBy;
  final String status;

  InternalStockTransfer({
    required this.voucherNo,
    required this.voucherDate,
    required this.sourceStore,
    required this.destinationStore,
    required this.itemsTransferred,
    required this.createdBy,
    required this.approvedBy,
    required this.status,
  });

  factory InternalStockTransfer.fromJson(Map<String, dynamic> json) {
    // Function to safely extract values with multiple key possibilities
    String getFieldValue(List<String> keys, {String defaultValue = ''}) {
      for (var key in keys) {
        if (json.containsKey(key) && json[key] != null && json[key].toString().isNotEmpty) {
          return json[key].toString();
        }
      }
      return defaultValue;
    }

    // Extract user information - try multiple approaches
    String extractUserName(String userType) {
      // Try direct name fields first
      final directName = getFieldValue(['${userType}Name', '${userType}_name']);
      if (directName.isNotEmpty) return directName;

      // Try user object
      if (json.containsKey('${userType}User') && json['${userType}User'] is Map) {
        final userData = json['${userType}User'] as Map<String, dynamic>;
        final nameFromUser = getFieldValue(['name', 'fullName', 'userName'], defaultValue: '');
        if (nameFromUser.isNotEmpty) return nameFromUser;

        // Try first + last name
        final firstName = userData['firstName']?.toString() ?? '';
        final lastName = userData['lastName']?.toString() ?? '';
        if (firstName.isNotEmpty || lastName.isNotEmpty) {
          return '$firstName $lastName'.trim();
        }
      }

      // Fallback to ID field
      return getFieldValue([userType, userType.toLowerCase(), userType.toUpperCase()]);
    }

    // Extract items information
    String extractItemsInfo() {
      // Try direct field first
      final directItems = getFieldValue(['itemsTransferred', 'items', 'itemDescription']);
      if (directItems.isNotEmpty) return directItems;

      // Try items array
      if (json.containsKey('items') && json['items'] is List) {
        final items = json['items'] as List;
        if (items.isNotEmpty) {
          return items.map((item) {
            if (item is Map) {
              final name = getFieldValue(['name', 'itemName', 'productName'], defaultValue: 'Item');
              final qty = getFieldValue(['quantity', 'qty', 'amount'], defaultValue: '1');
              return '$name - Qty: $qty';
            }
            return item.toString();
          }).join(', ');
        }
      }

      return '';
    }

    return InternalStockTransfer(
      voucherNo: getFieldValue(['voucherNo', 'VoucherNo', 'voucher_number', 'voucherCode'], defaultValue: 'N/A'),
      voucherDate: getFieldValue(['voucherDate', 'VoucherDate', 'voucher_date', 'date', 'createdDate'], defaultValue: 'N/A'),
      sourceStore: getFieldValue(['sourceStore', 'SourceStore', 'source_store', 'fromStore', 'fromLocation'], defaultValue: 'N/A'),
      destinationStore: getFieldValue(['destinationStore', 'DestinationStore', 'destination_store', 'toStore', 'toLocation'], defaultValue: 'N/A'),
      itemsTransferred: extractItemsInfo(),
      createdBy: extractUserName('createdBy'),
      approvedBy: extractUserName('approvedBy'),
      status: getFieldValue(['status', 'Status', 'state', 'transferStatus'], defaultValue: 'N/A'),
    );
  }
}

class _InternalTransferPageState extends State<InternalTransferPage> {
  List<InternalStockTransfer> transfers = [];
  bool loading = true;
  String error = "";
  String rawResponse = "";
  String apiUrlUsed = "";
  Map<String, dynamic>? apiStructure;

  // Statistics
  int pendingTransfers = 0;
  int approvedThisMonth = 0;
  int totalItemsTransferred = 0;
  int rejectedTransfers = 0;

  @override
  void initState() {
    super.initState();

    // Add sample data for demonstration
    _addSampleData();

    // Also try to fetch from API
    fetchInternalStockTransfers();
  }

  void _addSampleData() {
    // Add the sample data from your screenshot
    final sampleTransfer = InternalStockTransfer(
      voucherNo: "INTGKA0001/25",
      voucherDate: "8/30/2025",
      sourceStore: "-",
      destinationStore: "-",
      itemsTransferred: "Rubber - Qty: 1",
      createdBy: "Jhon Deo Nic",
      approvedBy: "-",
      status: "Pending",
    );

    setState(() {
      transfers.add(sampleTransfer);
      // Update statistics based on sample data
      pendingTransfers = 1;
      totalItemsTransferred = 1;
    });
  }

  // Helper function to convert Map<dynamic, dynamic> to Map<String, dynamic>
  Map<String, dynamic> _convertMap(Map<dynamic, dynamic> originalMap) {
    final Map<String, dynamic> convertedMap = {};
    originalMap.forEach((key, value) {
      convertedMap[key.toString()] = value;
    });
    return convertedMap;
  }

  Future<void> fetchInternalStockTransfers() async {
    try {
      final urls = [
        "http://196.189.188.231:7004/api/InternalStockTransferFGToFGStore",
        "http://196.189.188.231:7004/api/InternalStockTransferGRMToProduction"
      ];

      for (var url in urls) {
        setState(() {
          apiUrlUsed = url;
          loading = true;
        });

        print('🔄 Calling API: $url');

        final response = await http.get(
          Uri.parse(url),
          headers: {
            "Authorization": "Bearer ${widget.token}",
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        );

        print('📊 Response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          setState(() => rawResponse = response.body);

          // Parse and analyze the response
          final data = json.decode(response.body);
          setState(() => apiStructure = _analyzeApiStructure(data));

          print('🔍 API Structure: ${apiStructure?.keys.toList()}');

          List<InternalStockTransfer> fetched = [];

          // Handle different response structures
          if (data is List) {
            print('✅ Response is a List with ${data.length} items');
            for (var item in data) {
              if (item is Map) {
                try {
                  // Convert Map<dynamic, dynamic> to Map<String, dynamic>
                  final convertedItem = _convertMap(item);
                  final transfer = InternalStockTransfer.fromJson(convertedItem);
                  fetched.add(transfer);
                } catch (e) {
                  print('❌ Error parsing item: $e');
                }
              }
            }
          }
          else if (data is Map) {
            print('✅ Response is a Map with keys: ${data.keys.toList()}');

            // Convert Map<dynamic, dynamic> to Map<String, dynamic>
            final convertedData = _convertMap(data);

            // Check for common response patterns
            final List<dynamic>? itemsList = _extractItemsList(convertedData);

            if (itemsList != null) {
              print('✅ Found ${itemsList.length} items in data structure');
              for (var item in itemsList) {
                if (item is Map) {
                  try {
                    // Convert Map<dynamic, dynamic> to Map<String, dynamic>
                    final convertedItem = _convertMap(item);
                    final transfer = InternalStockTransfer.fromJson(convertedItem);
                    fetched.add(transfer);
                  } catch (e) {
                    print('❌ Error parsing item: $e');
                  }
                }
              }
            } else {
              // Try to process as single object
              try {
                final transfer = InternalStockTransfer.fromJson(convertedData);
                fetched.add(transfer);
              } catch (e) {
                print('❌ Error parsing as single object: $e');
              }
            }
          }

          if (fetched.isNotEmpty) {
            print('🎉 Successfully parsed ${fetched.length} transfers');
            _calculateStatistics(fetched);

            setState(() {
              transfers = fetched;
              loading = false;
            });
            return;
          } else {
            print('⚠️ No transfers found in the response, using sample data');
            setState(() {
              loading = false;
            });
          }
        } else if (response.statusCode == 401) {
          setState(() {
            error = "Authentication failed. Please login again.";
            loading = false;
          });
          return;
        } else {
          print('❌ API Error: ${response.statusCode}');
          setState(() {
            error = "Server returned ${response.statusCode}";
            loading = false;
          });
        }
      }
    } catch (e) {
      print('💥 Exception: $e');
      setState(() {
        error = "Failed to load transfers: $e";
        loading = false;
      });
    }
  }

  // Helper to extract items from various response structures
  List<dynamic>? _extractItemsList(Map<String, dynamic> data) {
    final List<String> possibleArrayKeys = [
      'data', 'items', 'transfers', 'results', 'content',
      'list', 'array', 'stockTransfers', 'internalTransfers'
    ];

    for (var key in possibleArrayKeys) {
      if (data.containsKey(key) && data[key] is List) {
        return data[key] as List<dynamic>;
      }
    }

    return null;
  }

  // Analyze API response structure
  Map<String, dynamic> _analyzeApiStructure(dynamic data) {
    final structure = <String, dynamic>{};

    if (data is Map) {
      // Convert Map<dynamic, dynamic> to Map<String, dynamic>
      final convertedData = _convertMap(data);
      structure['type'] = 'Map';
      structure['keys'] = convertedData.keys.toList();

      // Analyze first few items if it contains a list
      for (var key in convertedData.keys) {
        if (convertedData[key] is List && (convertedData[key] as List).isNotEmpty) {
          final firstItem = (convertedData[key] as List).first;
          if (firstItem is Map) {
            // Convert Map<dynamic, dynamic> to Map<String, dynamic>
            final convertedItem = _convertMap(firstItem);
            structure['item_keys'] = convertedItem.keys.toList();
            break;
          }
        }
      }
    } else if (data is List && data.isNotEmpty && data.first is Map) {
      structure['type'] = 'List';
      // Convert Map<dynamic, dynamic> to Map<String, dynamic>
      final convertedItem = _convertMap(data.first as Map<dynamic, dynamic>);
      structure['item_keys'] = convertedItem.keys.toList();
    }

    return structure;
  }

  void _calculateStatistics(List<InternalStockTransfer> transfers) {
    int pending = 0;
    int approved = 0;
    int rejected = 0;
    int totalItems = 0;

    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;

    for (var transfer in transfers) {
      if (transfer.status.toLowerCase().contains('pending')) pending++;
      if (transfer.status.toLowerCase().contains('reject')) rejected++;

      if (transfer.status.toLowerCase().contains('approve')) {
        try {
          final dateParts = transfer.voucherDate.split('/');
          if (dateParts.length == 3) {
            final month = int.tryParse(dateParts[0]);
            final year = int.tryParse(dateParts[2]);

            if (month != null && year != null && month == currentMonth && year == currentYear) {
              approved++;
            }
          }
        } catch (e) {
          // Date parsing failed, skip
        }
      }

      // Extract quantity from items text
      try {
        final match = RegExp(r'Qty:\s*(\d+)').firstMatch(transfer.itemsTransferred);
        if (match != null && match.groupCount >= 1) {
          totalItems += int.parse(match.group(1)!);
        } else {
          totalItems++; // Count as 1 if no quantity found
        }
      } catch (e) {
        totalItems++;
      }
    }

    setState(() {
      pendingTransfers = pending;
      approvedThisMonth = approved;
      rejectedTransfers = rejected;
      totalItemsTransferred = totalItems;
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      loading = true;
      error = "";
      transfers = [];
      rawResponse = "";
      apiStructure = null;
      pendingTransfers = 0;
      approvedThisMonth = 0;
      totalItemsTransferred = 0;
      rejectedTransfers = 0;
    });

    // Clear sample data and fetch from API
    await fetchInternalStockTransfers();

    // If API fails, add sample data again
    if (transfers.isEmpty && error.isEmpty) {
      _addSampleData();
    }
  }

  Widget _buildStatCard(String title, int value, Color color) {
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value.toString(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kaya Food Manufacturing", style: TextStyle(fontSize: 16)),
        backgroundColor: Colors.blue[700],
        actions: [
          IconButton(icon: const Icon(Icons.refresh, size: 20), onPressed: _refreshData),
          if (rawResponse.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.bug_report, size: 20),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('API Debug Information'),
                    content: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('API Endpoint: $apiUrlUsed', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          if (apiStructure != null) ...[
                            const Text('Detected Structure:', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('Type: ${apiStructure!['type']}'),
                            if (apiStructure!.containsKey('keys'))
                              Text('Keys: ${apiStructure!['keys'].join(', ')}'),
                            if (apiStructure!.containsKey('item_keys'))
                              Text('Item Keys: ${apiStructure!['item_keys'].join(', ')}'),
                            const SizedBox(height: 10),
                          ],
                          const Text('Raw Response (first 200 chars):', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(
                            rawResponse.length > 200 ? '${rawResponse.substring(0, 200)}...' : rawResponse,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close')
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error.isNotEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(error, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _refreshData, child: const Text('Retry')),
          ],
        ),
      )
          : Column(
        children: [
          // Statistics Cards
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              childAspectRatio: 1.5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                _buildStatCard('Pending Transfer', pendingTransfers, Colors.orange),
                _buildStatCard('Approved This Month', approvedThisMonth, Colors.green),
                _buildStatCard('Total Items', totalItemsTransferred, Colors.blue),
                _buildStatCard('Rejected Transfer', rejectedTransfers, Colors.red),
              ],
            ),
          ),

          // Header section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Internal Stock Transfer",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
              ],
            ),
          ),

          // Company dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: DropdownButtonFormField(
              decoration: InputDecoration(
                labelText: 'All Companies',
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                isDense: true,
              ),
              items: ['Search...'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: const TextStyle(fontSize: 14)),
                );
              }).toList(),
              onChanged: (newValue) {},
            ),
          ),

          // Table title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Internal Stock Transfers",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Data Table
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              child: transfers.isEmpty
                  ? const Center(child: Text('No transfer data available'))
                  : Scrollbar(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 16,
                    dataRowMinHeight: 40,
                    dataRowMaxHeight: 60,
                    headingRowHeight: 40,
                    columns: const [
                      DataColumn(label: Text('Voucher No', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Source', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Destination', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Items', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Created By', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Approved By', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Actions', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                    ],
                    rows: transfers.map((transfer) {
                      return DataRow(
                        cells: [
                          DataCell(Text(
                            transfer.voucherNo,
                            style: const TextStyle(fontSize: 11),
                          )),
                          DataCell(Text(
                            transfer.voucherDate,
                            style: const TextStyle(fontSize: 11),
                          )),
                          DataCell(Text(
                            transfer.sourceStore,
                            style: const TextStyle(fontSize: 11),
                          )),
                          DataCell(Text(
                            transfer.destinationStore,
                            style: const TextStyle(fontSize: 11),
                          )),
                          DataCell(Text(
                            transfer.itemsTransferred,
                            style: const TextStyle(fontSize: 11),
                          )),
                          DataCell(Text(
                            transfer.createdBy,
                            style: const TextStyle(fontSize: 11),
                          )),
                          DataCell(Text(
                            transfer.approvedBy,
                            style: const TextStyle(fontSize: 11),
                          )),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              decoration: BoxDecoration(
                                color: transfer.status.toLowerCase().contains('approve') ? Colors.green[100] :
                                transfer.status.toLowerCase().contains('pending') ? Colors.orange[100] :
                                transfer.status.toLowerCase().contains('reject') ? Colors.red[100] :
                                Colors.grey[300],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                transfer.status,
                                style: const TextStyle(fontSize: 11),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          DataCell(
                            IconButton(
                              icon: const Icon(Icons.visibility, size: 16),
                              onPressed: () {},
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}