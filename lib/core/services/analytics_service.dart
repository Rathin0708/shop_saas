import 'package:shop_managment_system/features/billing/domain/entities/bill.dart';
import 'package:shop_managment_system/features/inventory/domain/entities/product.dart';

class Insight {
  final String title;
  final String description;
  final String impact; // High, Medium, Low
  final dynamic value;

  Insight({required this.title, required this.description, required this.impact, this.value});
}

class AnalyticsService {
  static List<Insight> generateSalesInsights(List<Bill> history, List<Product> inventory) {
    List<Insight> insights = [];

    if (history.isEmpty) return [];

    // 1. Peak Hour Insight
    final hourCounts = <int, int>{};
    for (var bill in history) {
      final hour = bill.createdAt.hour;
      hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
    }
    final peakHour = hourCounts.entries.isNotEmpty 
        ? hourCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key 
        : 12;
    
    insights.add(Insight(
      title: 'Peak Store Activity',
      description: 'Your busiest hour is around ${peakHour > 12 ? peakHour - 12 : peakHour} ${peakHour >= 12 ? 'PM' : 'AM'}.',
      impact: 'Medium',
    ));

    // 2. High Velocity Item Insight (AI-like prediction)
    final productSales = <String, int>{};
    for (var bill in history) {
      for (var item in bill.items) {
        productSales[item.productId] = (productSales[item.productId] ?? 0) + item.quantity;
      }
    }

    if (productSales.isNotEmpty) {
      final topSellingId = productSales.entries.reduce((a, b) => a.value > b.value ? a : b).key;
      final topProduct = inventory.firstWhere((p) => p.id == topSellingId, orElse: () => inventory.first);
      
      insights.add(Insight(
        title: 'High Velocity Alert',
        description: '${topProduct.name} is selling fast. Consider increasing stock by 20%.',
        impact: 'High',
      ));
    }

    // 3. Low Margin Insight
    final lowMarginItems = inventory.where((p) => (p.sellingPrice - p.purchasePrice) / p.sellingPrice < 0.1).toList();
    if (lowMarginItems.isNotEmpty) {
      insights.add(Insight(
        title: 'Profit Optimization',
        description: 'You have ${lowMarginItems.length} items with less than 10% margin.',
        impact: 'Medium',
      ));
    }

    return insights;
  }

  static double calculateGrowth(List<Bill> history) {
    if (history.length < 10) return 0.0;
    // Simple logic: compare last 5 bills vs 5 before that
    final last5 = history.sublist(history.length - 5).fold(0.0, (sum, b) => sum + b.totalAmount);
    final prev5 = history.sublist(history.length - 10, history.length - 5).fold(0.0, (sum, b) => sum + b.totalAmount);
    
    if (prev5 == 0) return 0.0;
    return ((last5 - prev5) / prev5) * 100;
  }
}
