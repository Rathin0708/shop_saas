import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shop_managment_system/features/expenses/presentation/providers/expense_provider.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  final List<String> _categories = ['Rent', 'Salaries', 'Bills', 'Inventory', 'Marketing', 'Maintenance', 'Other'];
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expenseProvider);
    final filteredExpenses = _selectedCategory == 'All' 
        ? state.expenses 
        : state.expenses.where((e) => e.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Financial Expense Tracker', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          ElevatedButton.icon(
            onPressed: () => _showAddDialog(context, ref),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('New Expense Record'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary, 
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
          ),
          const SizedBox(width: 24),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsHeader(state.expenses),
            const SizedBox(height: 32),
            
            Row(
              children: [
                _buildCategoryFilter(),
                const Spacer(),
                Text('${filteredExpenses.length} Records Found', style: TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 20),

            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // List
                  Expanded(
                    flex: 7,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppColors.softShadow,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          _buildTableHeader(),
                          Expanded(
                            child: state.isLoading
                                ? const Center(child: CircularProgressIndicator())
                                : filteredExpenses.isEmpty
                                    ? _buildEmptyState()
                                    : ListView.separated(
                                        itemCount: filteredExpenses.length,
                                        separatorBuilder: (ctx, i) => Divider(height: 1, color: Colors.black.withOpacity(0.05)),
                                        itemBuilder: (ctx, i) => _ExpenseRow(
                                          expense: filteredExpenses[i],
                                          onDelete: () => _confirmDelete(filteredExpenses[i].id),
                                        ),
                                      ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                  // Category Breakdown Side Panel
                  Expanded(
                    flex: 3,
                    child: _buildBreakdownPanel(state.expenses),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsHeader(List<Expense> expenses) {
    final now = DateTime.now();
    final today = expenses.where((e) => e.date.day == now.day && e.date.month == now.month).fold(0.0, (sum, e) => sum + e.amount);
    final month = expenses.where((e) => e.date.month == now.month && e.date.year == now.year).fold(0.0, (sum, e) => sum + e.amount);
    final recurring = expenses.where((e) => e.isRecurring).fold(0.0, (sum, e) => sum + e.amount);

    return Row(
      children: [
        _KpiCard(title: "TODAY'S OUTFLOW", value: today, icon: Icons.today_rounded, color: AppColors.error),
        const SizedBox(width: 16),
        _KpiCard(title: "MONTHLY TOTAL", value: month, icon: Icons.calendar_month_rounded, color: AppColors.warning),
        const SizedBox(width: 16),
        _KpiCard(title: "RECURRING (AUTO)", value: recurring, icon: Icons.sync_rounded, color: AppColors.primary),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.black.withOpacity(0.05))),
      child: Row(
        children: ['All', ..._categories].map((cat) {
          final isSel = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSel,
              onSelected: (val) => setState(() => _selectedCategory = cat),
              backgroundColor: Colors.transparent,
              selectedColor: AppColors.primary.withOpacity(0.1),
              labelStyle: TextStyle(color: isSel ? AppColors.primary : AppColors.textSecondary, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, fontSize: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBreakdownPanel(List<Expense> expenses) {
    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final Map<String, double> catMap = {};
    for (var cat in _categories) {
      catMap[cat] = expenses.where((e) => e.category == cat).fold(0.0, (sum, e) => sum + e.amount);
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: AppColors.softShadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Category Breakdown', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          if (total == 0) 
            const Center(child: Text('No data for breakdown'))
          else
            ...catMap.entries.where((e) => e.value > 0).map((e) {
              final percent = e.value / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('₹${e.value.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: percent, minHeight: 6, backgroundColor: AppColors.background, color: _getCatColor(e.key)),
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Color _getCatColor(String cat) {
    switch (cat) {
      case 'Rent': return Colors.orange;
      case 'Salaries': return Colors.blue;
      case 'Bills': return Colors.purple;
      case 'Inventory': return Colors.teal;
      case 'Marketing': return Colors.pink;
      default: return AppColors.primary;
    }
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: AppColors.background,
      child: Row(
        children: const [
          _TH('Transaction Date', flex: 2),
          _TH('Title & Description', flex: 4),
          _TH('Category', flex: 2),
          _TH('Recurring', flex: 1),
          _TH('Amount', flex: 2),
          _TH('Actions', flex: 1, align: TextAlign.end),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_rounded, size: 64, color: Colors.grey[200]),
          const SizedBox(height: 16),
          Text('No expenses found', style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedCat = _categories.first;
    bool isRecurring = false;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text('Record New Expense', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 480,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(label: 'TRANSACTION TITLE', controller: titleCtrl, hint: 'e.g. Monthly Rent', validator: (v) => v!.isEmpty ? 'Required' : null),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: AppTextField(label: 'AMOUNT', controller: amountCtrl, hint: '0.00', keyboardType: TextInputType.number, validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CATEGORY', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: selectedCat,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.background,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                              ),
                              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))).toList(),
                              onChanged: (v) => setDlgState(() => selectedCat = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(label: 'DESCRIPTION (OPTIONAL)', controller: descCtrl, hint: 'Add notes here...'),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    title: const Text('Recurring Monthly Expense', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Automatically flags this expense every month.', style: TextStyle(fontSize: 12)),
                    value: isRecurring,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setDlgState(() => isRecurring = v!),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  ref.read(expenseProvider.notifier).addExpense(Expense(
                    id: '',
                    title: titleCtrl.text,
                    amount: double.parse(amountCtrl.text),
                    category: selectedCat,
                    date: DateTime.now(),
                    description: descCtrl.text,
                    isRecurring: isRecurring,
                  ));
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save Record'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove Record?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.error)),
        content: const Text('This action will permanently delete this expense record.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(onPressed: () { ref.read(expenseProvider.notifier).deleteExpense(id); Navigator.pop(ctx); }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), child: const Text('Delete')),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final double value;
  final IconData icon;
  final Color color;
  const _KpiCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: AppColors.softShadow),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text('₹${value.toStringAsFixed(0)}', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  final Expense expense;
  final VoidCallback onDelete;
  const _ExpenseRow({required this.expense, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(DateFormat('dd MMM yyyy, HH:mm').format(expense.date), style: TextStyle(color: AppColors.textSecondary, fontSize: 13))),
          Expanded(
            flex: 4, 
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(expense.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                if (expense.description?.isNotEmpty ?? false) Text(expense.description!, style: TextStyle(fontSize: 11, color: AppColors.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            )
          ),
          Expanded(flex: 2, child: _CategoryBadge(cat: expense.category)),
          Expanded(flex: 1, child: expense.isRecurring ? const Icon(Icons.sync_rounded, color: AppColors.primary, size: 18) : const SizedBox.shrink()),
          Expanded(flex: 2, child: Text('₹${expense.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.error, fontSize: 15))),
          Expanded(flex: 1, child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20), onPressed: onDelete),
            ],
          )),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String cat;
  const _CategoryBadge({required this.cat});

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(6)),
        child: Text(cat, style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign align;
  const _TH(this.text, {required this.flex, this.align = TextAlign.start});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex, 
      child: Text(
        text.toUpperCase(), 
        style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1),
        textAlign: align,
      )
    );
  }
}
