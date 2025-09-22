import 'dart:convert';

double _toDouble(dynamic v) {
  if (v == null) return 0.0;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0.0;
  return 0.0;
}


DateTime? _toDateTime(dynamic v) {
  if (v == null) return null;
  if (v is DateTime) return v.toUtc();
  if (v is String) {
    final parsed = DateTime.tryParse(v);
    return parsed?.toUtc();
  }
  return null;
}

/* Main Model */
class DashboardReport {
  final SalesMetrics salesMetrics;
  final PurchaseMetrics purchaseMetrics;
  final InventoryMetrics inventoryMetrics;
  final ActivityMetrics activityMetrics;

  DashboardReport({
    required this.salesMetrics,
    required this.purchaseMetrics,
    required this.inventoryMetrics,
    required this.activityMetrics,
  });

  factory DashboardReport.fromJson(Map<String, dynamic> json) {
    return DashboardReport(
      salesMetrics: SalesMetrics.fromJson(json['salesMetrics'] ?? {}),
      purchaseMetrics: PurchaseMetrics.fromJson(json['purchaseMetrics'] ?? {}),
      inventoryMetrics: InventoryMetrics.fromJson(json['inventoryMetrics'] ?? {}),
      activityMetrics: ActivityMetrics.fromJson(json['activityMetrics'] ?? {}),
    );
  }
}

/* SalesMetrics */
class SalesMetrics {
  final SalesTotals salesTotals;
  final List<RecentSale> recentSales;
  final List<TopProduct> topProducts;
  final List<TopCustomer> topCustomers;
  final CollectionsOverview collectionsOverview;

  SalesMetrics({
    required this.salesTotals,
    required this.recentSales,
    required this.topProducts,
    required this.topCustomers,
    required this.collectionsOverview,
  });

  factory SalesMetrics.fromJson(Map<String, dynamic> json) {
    return SalesMetrics(
      salesTotals: SalesTotals.fromJson(json['salesTotals'] ?? {}),
      recentSales: (json['recentSales'] as List<dynamic>?)
          ?.map((e) => RecentSale.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      topProducts: (json['topProducts'] as List<dynamic>?)
          ?.map((e) => TopProduct.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      topCustomers: (json['topCustomers'] as List<dynamic>?)
          ?.map((e) => TopCustomer.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      collectionsOverview:
      CollectionsOverview.fromJson(json['collectionsOverview'] ?? {}),
    );
  }
}

class SalesTotals {
  final double todaySales;
  final double thisWeekSales;
  final double thisMonthSales;

  SalesTotals({
    required this.todaySales,
    required this.thisWeekSales,
    required this.thisMonthSales,
  });

  factory SalesTotals.fromJson(Map<String, dynamic> json) {
    return SalesTotals(
      todaySales: _toDouble(json['todaySales']),
      thisWeekSales: _toDouble(json['thisWeekSales']),
      thisMonthSales: _toDouble(json['thisMonthSales']),
    );
  }
}

class RecentSale {
  final String salesID;
  final String voucherNo;
  final DateTime? voucherDate;
  final double totalPrice;
  final String customerName;

  RecentSale({
    required this.salesID,
    required this.voucherNo,
    required this.voucherDate,
    required this.totalPrice,
    required this.customerName,
  });

  factory RecentSale.fromJson(Map<String, dynamic> json) {
    return RecentSale(
      salesID: json['salesID']?.toString() ?? '',
      voucherNo: json['voucherNo']?.toString() ?? '',
      voucherDate: _toDateTime(json['voucherDate']),
      totalPrice: _toDouble(json['totalPrice']),
      customerName: json['customerName']?.toString() ?? '',
    );
  }
}

class TopProduct {
  final String materialID;
  final String materialName;
  final double totalSales;
  final double quantitySold;

  TopProduct({
    required this.materialID,
    required this.materialName,
    required this.totalSales,
    required this.quantitySold,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      materialID: json['materialID']?.toString() ?? '',
      materialName: json['materialName']?.toString() ?? '',
      totalSales: _toDouble(json['totalSales']),
      quantitySold: _toDouble(json['quantitySold']),
    );
  }
}

class TopCustomer {
  final String customerID;
  final String customerName;
  final double totalPurchases;

  TopCustomer({
    required this.customerID,
    required this.customerName,
    required this.totalPurchases,
  });

  factory TopCustomer.fromJson(Map<String, dynamic> json) {
    return TopCustomer(
      customerID: json['customerID']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      totalPurchases: _toDouble(json['totalPurchases']),
    );
  }
}

class CollectionsOverview {
  final double totalOwed;
  final double overdueAmount;
  final int overdueCount;

  CollectionsOverview({
    required this.totalOwed,
    required this.overdueAmount,
    required this.overdueCount,
  });

  factory CollectionsOverview.fromJson(Map<String, dynamic> json) {
    return CollectionsOverview(
      totalOwed: _toDouble(json['totalOwed']),
      overdueAmount: _toDouble(json['overdueAmount']),
      overdueCount: (json['overdueCount'] ?? 0) is int
          ? json['overdueCount']
          : (int.tryParse(json['overdueCount']?.toString() ?? '') ?? 0),
    );
  }
}

/* ---------------- PurchaseMetrics ---------------- */
class PurchaseMetrics {
  final int pendingPurchaseOrdersCount;
  final List<PendingPurchase> pendingPurchases;
  final List<RecentPayment> recentPayments;
  final List<SupplierPerformance> supplierPerformance;

  PurchaseMetrics({
    required this.pendingPurchaseOrdersCount,
    required this.pendingPurchases,
    required this.recentPayments,
    required this.supplierPerformance,
  });

  factory PurchaseMetrics.fromJson(Map<String, dynamic> json) {
    return PurchaseMetrics(
      pendingPurchaseOrdersCount: json['pendingPurchaseOrdersCount'] ?? 0,
      pendingPurchases: (json['pendingPurchases'] as List<dynamic>?)
          ?.map((e) => PendingPurchase.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      recentPayments: (json['recentPayments'] as List<dynamic>?)
          ?.map((e) => RecentPayment.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      supplierPerformance: (json['supplierPerformance'] as List<dynamic>?)
          ?.map((e) => SupplierPerformance.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

class PendingPurchase {
  final String id;
  final String voucherNo;
  final DateTime? voucherDate;
  final String supplierName;
  final double totalAmount;

  PendingPurchase({
    required this.id,
    required this.voucherNo,
    required this.voucherDate,
    required this.supplierName,
    required this.totalAmount,
  });

  factory PendingPurchase.fromJson(Map<String, dynamic> json) {
    return PendingPurchase(
      id: json['id']?.toString() ?? '',
      voucherNo: json['voucherNo']?.toString() ?? '',
      voucherDate: _toDateTime(json['voucherDate']),
      supplierName: json['supplierName']?.toString() ?? '',
      totalAmount: _toDouble(json['totalAmount']),
    );
  }
}

class RecentPayment {
  final String id;
  final String voucherNo;
  final DateTime? voucherDate;
  final double amount;
  final String beneficiaryType;
  final String beneficiaryName;

  RecentPayment({
    required this.id,
    required this.voucherNo,
    required this.voucherDate,
    required this.amount,
    required this.beneficiaryType,
    required this.beneficiaryName,
  });

  factory RecentPayment.fromJson(Map<String, dynamic> json) {
    return RecentPayment(
      id: json['id']?.toString() ?? '',
      voucherNo: json['voucherNo']?.toString() ?? '',
      voucherDate: _toDateTime(json['voucherDate']),
      amount: _toDouble(json['amount']),
      beneficiaryType: json['beneficiaryType']?.toString() ?? '',
      beneficiaryName: json['beneficiaryName']?.toString() ?? '',
    );
  }
}

class SupplierPerformance {
  final String supplierID;
  final String supplierName;
  final double onTimeDeliveryRate;
  final int totalOrders;
  final String performanceStatus;

  SupplierPerformance({
    required this.supplierID,
    required this.supplierName,
    required this.onTimeDeliveryRate,
    required this.totalOrders,
    required this.performanceStatus,
  });

  factory SupplierPerformance.fromJson(Map<String, dynamic> json) {
    return SupplierPerformance(
      supplierID: json['supplierID']?.toString() ?? '',
      supplierName: json['supplierName']?.toString() ?? '',
      onTimeDeliveryRate: _toDouble(json['onTimeDeliveryRate']),
      totalOrders: (json['totalOrders'] ?? 0) is int
          ? json['totalOrders']
          : (int.tryParse(json['totalOrders']?.toString() ?? '') ?? 0),
      performanceStatus: json['performanceStatus']?.toString() ?? '',
    );
  }
}

/* ---------------- InventoryMetrics ---------------- */
class InventoryMetrics {
  final List<LowStockAlert> lowStockAlerts;
  final StockIssuesSummary stockIssuesSummary;
  final StockValue stockValue;
  final List<RecentStockTransfer> recentStockTransfers;

  InventoryMetrics({
    required this.lowStockAlerts,
    required this.stockIssuesSummary,
    required this.stockValue,
    required this.recentStockTransfers,
  });

  factory InventoryMetrics.fromJson(Map<String, dynamic> json) {
    return InventoryMetrics(
      lowStockAlerts: (json['lowStockAlerts'] as List<dynamic>?)
          ?.map((e) => LowStockAlert.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      stockIssuesSummary:
      StockIssuesSummary.fromJson(json['stockIssuesSummary'] ?? {}),
      stockValue: StockValue.fromJson(json['stockValue'] ?? {}),
      recentStockTransfers: (json['recentStockTransfers'] as List<dynamic>?)
          ?.map((e) => RecentStockTransfer.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

class LowStockAlert {
  final String materialID;
  final String materialName;
  final double currentQuantity;
  final String materialType;
  final double reorderPoint;

  LowStockAlert({
    required this.materialID,
    required this.materialName,
    required this.currentQuantity,
    required this.materialType,
    required this.reorderPoint,
  });

  factory LowStockAlert.fromJson(Map<String, dynamic> json) {
    return LowStockAlert(
      materialID: json['materialID']?.toString() ?? '',
      materialName: json['materialName']?.toString() ?? '',
      currentQuantity: _toDouble(json['currentQuantity']),
      materialType: json['materialType']?.toString() ?? '',
      reorderPoint: _toDouble(json['reorderPoint']),
    );
  }
}

class StockIssuesSummary {
  final int pendingCount;
  final List<StockIssue> recentIssues;

  StockIssuesSummary({
    required this.pendingCount,
    required this.recentIssues,
  });

  factory StockIssuesSummary.fromJson(Map<String, dynamic> json) {
    return StockIssuesSummary(
      pendingCount: json['pendingCount'] ?? 0,
      recentIssues: (json['recentIssues'] as List<dynamic>?)
          ?.map((e) => StockIssue.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

class StockIssue {
  final String said;
  final String voucherNo;
  final DateTime? voucherDate;
  final String type;

  StockIssue({
    required this.said,
    required this.voucherNo,
    required this.voucherDate,
    required this.type,
  });

  factory StockIssue.fromJson(Map<String, dynamic> json) {
    return StockIssue(
      said: json['said']?.toString() ?? '',
      voucherNo: json['voucherNo']?.toString() ?? '',
      voucherDate: _toDateTime(json['voucherDate']),
      type: json['type']?.toString() ?? '',
    );
  }
}

class StockValue {
  final double totalRawMaterialValue;
  final double totalFinishedGoodsValue;
  final double totalStockValue;

  StockValue({
    required this.totalRawMaterialValue,
    required this.totalFinishedGoodsValue,
    required this.totalStockValue,
  });

  factory StockValue.fromJson(Map<String, dynamic> json) {
    return StockValue(
      totalRawMaterialValue: _toDouble(json['totalRawMaterialValue']),
      totalFinishedGoodsValue: _toDouble(json['totalFinishedGoodsValue']),
      totalStockValue: _toDouble(json['totalStockValue']),
    );
  }
}

class RecentStockTransfer {
  final String voucherNo;
  final DateTime? voucherDate;
  final String materialID;
  final String materialName;
  final String materialType;
  final double quantity;
  final String transferType;

  RecentStockTransfer({
    required this.voucherNo,
    required this.voucherDate,
    required this.materialID,
    required this.materialName,
    required this.materialType,
    required this.quantity,
    required this.transferType,
  });

  factory RecentStockTransfer.fromJson(Map<String, dynamic> json) {
    return RecentStockTransfer(
      voucherNo: json['voucherNo']?.toString() ?? '',
      voucherDate: _toDateTime(json['voucherDate']),
      materialID: json['materialID']?.toString() ?? '',
      materialName: json['materialName']?.toString() ?? '',
      materialType: json['materialType']?.toString() ?? '',
      quantity: _toDouble(json['quantity']),
      transferType: json['transferType']?.toString() ?? '',
    );
  }
}

/* ---------------- ActivityMetrics ---------------- */
class ActivityMetrics {
  final ActiveUsers activeUsers;
  final List<RecentActivity> recentActivities;
  final PendingApprovals pendingApprovals;

  ActivityMetrics({
    required this.activeUsers,
    required this.recentActivities,
    required this.pendingApprovals,
  });

  factory ActivityMetrics.fromJson(Map<String, dynamic> json) {
    return ActivityMetrics(
      activeUsers: ActiveUsers.fromJson(json['activeUsers'] ?? {}),
      recentActivities: (json['recentActivities'] as List<dynamic>?)
          ?.map((e) => RecentActivity.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      pendingApprovals:
      PendingApprovals.fromJson(json['pendingApprovals'] ?? {}),
    );
  }
}

class ActiveUsers {
  final int count;
  final List<UserMini> users;

  ActiveUsers({
    required this.count,
    required this.users,
  });

  factory ActiveUsers.fromJson(Map<String, dynamic> json) {
    return ActiveUsers(
      count: json['count'] ?? 0,
      users: (json['users'] as List<dynamic>?)
          ?.map((e) => UserMini.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

class UserMini {
  final String userID;
  final String fullName;
  final String email;
  final DateTime? lastActive;

  UserMini({
    required this.userID,
    required this.fullName,
    required this.email,
    required this.lastActive,
  });

  factory UserMini.fromJson(Map<String, dynamic> json) {
    return UserMini(
      userID: json['userID']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      lastActive: _toDateTime(json['lastActive']),
    );
  }
}

class RecentActivity {
  final DateTime? timestamp;
  final String userName;
  final String activityType;
  final String entityType;
  final String description;

  RecentActivity({
    required this.timestamp,
    required this.userName,
    required this.activityType,
    required this.entityType,
    required this.description,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
      timestamp: _toDateTime(json['timestamp']),
      userName: json['userName']?.toString() ?? '',
      activityType: json['activityType']?.toString() ?? '',
      entityType: json['entityType']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}

class PendingApprovals {
  final int totalCount;
  final Map<String, int> breakdownByType;

  PendingApprovals({
    required this.totalCount,
    required this.breakdownByType,
  });

  factory PendingApprovals.fromJson(Map<String, dynamic> json) {
    final map = <String, int>{};
    if (json['breakdownByType'] is Map) {
      (json['breakdownByType'] as Map).forEach((k, v) {
        map[k?.toString() ?? ''] = (v ?? 0) is int
            ? v
            : (int.tryParse(v?.toString() ?? '') ?? 0);
      });
    }
    return PendingApprovals(
      totalCount: json['totalCount'] ?? 0,
      breakdownByType: map,
    );
  }
}
class UsersActivityChartData {
  final DateTime? dateCreated;
  final int? totalUsers;

  UsersActivityChartData({
    this.dateCreated,
    this.totalUsers,
  });

  factory UsersActivityChartData.fromJson(Map<String, dynamic> json) {
    return UsersActivityChartData(
      dateCreated: _toDateTime(json['dateCreated']),
      totalUsers: json['totalUsers'],
    );
  }
}
