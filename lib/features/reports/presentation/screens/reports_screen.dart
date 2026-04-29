import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/features/billing/presentation/providers/billing_provider.dart';
import 'package:shop_managment_system/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:shop_managment_system/features/settings/presentation/providers/settings_provider.dart';
import 'package:shop_managment_system/features/expenses/presentation/providers/expense_provider.dart';
import 'package:shop_managment_system/features/billing/domain/entities/bill.dart';
import 'package:shop_managment_system/core/services/analytics_service.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _dateRange = 'today';

  List<Bill> _getBillsForRange(List<Bill> history) {
    final now = DateTime.now();
    switch (_dateRange) {
      case 'today':
        final today = DateTime(now.year, now.month, now.day);
        return history.where((b) => b.createdAt.isAfter(today)).toList();
      case 'week':
        final weekAgo = now.subtract(const Duration(days: 7));
        return history.where((b) => b.createdAt.isAfter(weekAgo)).toList();
      case 'month':
        final monthAgo = DateTime(now.year, now.month - 1, now.day);
        return history.where((b) => b.createdAt.isAfter(monthAgo)).toList();
      case 'all':
      default:
        return history;
    }
  }

  List<Expense> _getExpensesForRange(List<Expense> expenses) {
    final now = DateTime.now();
    switch (_dateRange) {
      case 'today':
        final today = DateTime(now.year, now.month, now.day);
        return expenses.where((e) => e.date.isAfter(today)).toList();
      case 'week':
        final weekAgo = now.subtract(const Duration(days: 7));
        return expenses.where((e) => e.date.isAfter(weekAgo)).toList();
      case 'month':
        final monthAgo = DateTime(now.year, now.month - 1, now.day);
        return expenses.where((e) => e.date.isAfter(monthAgo)).toList();
      case 'all':
      default:
        return expenses;
    }
  }

  @override
  Widget build(BuildContext context) {
    final billingState = ref.watch(billingProvider);
    final inventoryState = ref.watch(inventoryProvider);
    final settings = ref.watch(settingsProvider);

    final bills = _getBillsForRange(billingState.history);

    // ── Analytics computation ──────────────────────────────────────────────
    final totalSales = bills.fold(0.0, (sum, b) => sum + b.totalAmount);

    final inventoryMap = {for (final p in inventoryState.products) p.id: p};
    double realProfit = 0;
    for (final bill in bills) {
      for (final item in bill.items) {
        final product = inventoryMap[item.productId];
        if (product != null) {
          final margin = (item.price - product.purchasePrice) * item.quantity;
          realProfit += margin;
        } else {
          realProfit += item.price * item.quantity * 0.20;
        }
      }
    }

    final expenseState = ref.watch(expenseProvider);
    final rangeExpenses = _getExpensesForRange(expenseState.expenses);
    final totalExpenses = rangeExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final netProfit = realProfit - totalExpenses;

    final Map<String, double> productSales = {};
    for (final bill in bills) {
      for (final item in bill.items) {
        productSales[item.productName] = (productSales[item.productName] ?? 0.0) + item.quantity.toDouble();
      }
    }
    final topProducts = (productSales.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(5).toList();

    final Map<String, int> paymentMethods = {};
    for (final bill in bills) {
      final pm = bill.paymentMethod ?? 'Cash';
      paymentMethods[pm] = (paymentMethods[pm] ?? 0) + 1;
    }

    final lowStock = inventoryState.products.where((p) => p.stockQuantity < 10).toList()..sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));

    final inventorySaleValue = inventoryState.products.fold(0.0, (sum, p) => sum + (p.sellingPrice * p.stockQuantity));

    // AI Insights
    final insights = AnalyticsService.generateSalesInsights(billingState.history, inventoryState.products);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Business Intelligence Center', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          Row(
            children: ['today', 'week', 'month', 'all'].map((range) {
              final isSelected = _dateRange == range;
              final labels = {'today': 'Today', 'week': '7D', 'month': '30D', 'all': 'All'};
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(labels[range]!),
                  selected: isSelected,
                  onSelected: (val) => setState(() => _dateRange = range),
                  selectedColor: AppColors.primary.withOpacity(0.15),
                  labelStyle: TextStyle(color: isSelected ? AppColors.primary : AppColors.textSecondary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                ),
              );
            }).toList(),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── AI INSIGHTS BAR ──────────────────────────────────
            _buildAIInsightsHeader(insights),
            const SizedBox(height: 32),

            // ─── KEY PERFORMANCE INDICATORS ────────────────────────
            Row(
              children: [
                _KpiCard(
                  title: 'Gross Revenue',
                  value: '${settings.currencySymbol}${totalSales.toStringAsFixed(0)}',
                  subtitle: '${bills.length} Total Sales',
                  icon: Icons.auto_graph_rounded,
                  gradient: AppColors.primaryGradient,
                ),
                const SizedBox(width: 16),
                _KpiCard(
                  title: 'Net Profit',
                  value: '${settings.currencySymbol}${netProfit.toStringAsFixed(0)}',
                  subtitle: 'Margin: ${totalSales > 0 ? (netProfit / totalSales * 100).toStringAsFixed(1) : 0}%',
                  icon: Icons.account_balance_wallet_rounded,
                  gradient: netProfit >= 0 ? AppColors.successGradient : AppColors.errorGradient,
                ),
                const SizedBox(width: 16),
                _KpiCard(
                  title: 'Inventory Value',
                  value: '${settings.currencySymbol}${inventorySaleValue.toStringAsFixed(0)}',
                  subtitle: '${inventoryState.products.length} SKU Registered',
                  icon: Icons.inventory_2_rounded,
                  gradient: AppColors.infoGradient,
                ),
                const SizedBox(width: 16),
                _KpiCard(
                  title: 'Total Expenses',
                  value: '${settings.currencySymbol}${totalExpenses.toStringAsFixed(0)}',
                  subtitle: '${rangeExpenses.length} Expense Records',
                  icon: Icons.outbound_rounded,
                  gradient: AppColors.warningGradient,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ─── SECONDARY INSIGHTS ────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Sellers
                Expanded(
                  flex: 3,
                  child: _InsightCard(
                    title: 'Top Performing Items',
                    subtitle: 'Most sold products in this period',
                    child: topProducts.isEmpty
                        ? const _EmptyState(icon: Icons.bar_chart_rounded, text: 'No sales data available')
                        : Column(
                            children: topProducts.asMap().entries.map((e) {
                              final entry = e.value;
                              final rank = e.key + 1;
                              final max = topProducts.first.value;
                              return _TopItemRow(name: entry.key, quantity: entry.value.toInt(), rank: rank, progress: entry.value / max);
                            }).toList(),
                          ),
                  ),
                ),
                const SizedBox(width: 24),
                // Payment Methods
                Expanded(
                  flex: 2,
                  child: _InsightCard(
                    title: 'Payment Distribution',
                    subtitle: 'Preferred checkout methods',
                    child: paymentMethods.isEmpty
                        ? const _EmptyState(icon: Icons.pie_chart_rounded, text: 'No data')
                        : Column(
                            children: paymentMethods.entries.map((e) => _PaymentRow(method: e.key, count: e.value, total: bills.length)).toList(),
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ─── STOCK ALERTS ──────────────────────────────────────
            _InsightCard(
              title: 'Critical Inventory Status',
              subtitle: 'Items requiring immediate attention',
              child: lowStock.isEmpty
                  ? const _EmptyState(icon: Icons.check_circle_rounded, text: 'All items are well stocked')
                  : Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: lowStock.take(12).map((p) => _StockBadge(name: p.name, stock: p.stockQuantity)).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIInsightsHeader(List<Insight> insights) {
    if (insights.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Text('AI BUSINESS SUGGESTIONS', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 1, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: insights.map((insight) => Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black.withOpacity(0.03)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(insight.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const Spacer(),
                        _ImpactTag(impact: insight.impact),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(insight.description, style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                  ],
                ),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _ImpactTag extends StatelessWidget {
  final String impact;
  const _ImpactTag({required this.impact});

  @override
  Widget build(BuildContext context) {
    final color = impact == 'High' ? AppColors.error : (impact == 'Medium' ? AppColors.warning : AppColors.success);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(impact.toUpperCase(), style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w900)),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;

  const _KpiCard({required this.title, required this.value, required this.subtitle, required this.icon, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.softShadow,
        ),
        child: Stack(
          children: [
            Positioned(right: -10, top: -10, child: Icon(icon, color: Colors.white.withOpacity(0.15), size: 80)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(value, style: GoogleFonts.outfit(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _InsightCard({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}

class _TopItemRow extends StatelessWidget {
  final String name;
  final int quantity;
  final int rank;
  final double progress;

  const _TopItemRow({required this.name, required this.quantity, required this.rank, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          CircleAvatar(radius: 12, backgroundColor: AppColors.background, child: Text(rank.toString(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text('$quantity sold', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: progress, minHeight: 6, backgroundColor: AppColors.background, color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final String method;
  final int count;
  final int total;

  const _PaymentRow({required this.method, required this.count, required this.total});

  @override
  Widget build(BuildContext context) {
    final percent = (count / total * 100).toStringAsFixed(1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
            child: Icon(_getIcon(), size: 18, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(method, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text('$percent%', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  IconData _getIcon() {
    switch (method.toLowerCase()) {
      case 'cash': return Icons.payments_rounded;
      case 'card': return Icons.credit_card_rounded;
      case 'upi': return Icons.qr_code_2_rounded;
      case 'credit': return Icons.account_balance_wallet_rounded;
      default: return Icons.account_balance_rounded;
    }
  }
}

class _StockBadge extends StatelessWidget {
  final String name;
  final int stock;

  const _StockBadge({required this.name, required this.stock});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(width: 12),
          Text(stock.toString(), style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Icon(icon, color: Colors.grey[200], size: 48),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        ],
      ),
    );
  }
}
