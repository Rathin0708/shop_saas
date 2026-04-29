import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/features/customers/presentation/providers/customer_provider.dart';
import 'package:shop_managment_system/features/customers/domain/entities/customer.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerProvider);
    final filtered = ref.read(customerProvider.notifier).search(_searchQuery);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Customer Relationship Management', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          _ActionButton(
            label: 'Add New Customer', 
            icon: Icons.person_add_rounded, 
            color: AppColors.primary,
            onTap: () => _showAddEditDialog(context, ref),
          ),
          const SizedBox(width: 24),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            _buildStatsHeader(state.customers),
            const SizedBox(height: 32),
            _buildSearchBar(),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppColors.softShadow,
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _buildTableHeader(),
                    Expanded(
                      child: state.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : filtered.isEmpty
                              ? _buildEmptyState()
                              : ListView.separated(
                                  itemCount: filtered.length,
                                  separatorBuilder: (ctx, i) => Divider(height: 1, color: Colors.black.withOpacity(0.05)),
                                  itemBuilder: (ctx, i) => _CustomerRow(
                                    customer: filtered[i],
                                    onEdit: () => _showAddEditDialog(context, ref, customer: filtered[i]),
                                    onDelete: () => _confirmDelete(filtered[i]),
                                    onSettle: () => _showSettleDialog(context, ref, filtered[i]),
                                  ),
                                ),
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

  Widget _buildStatsHeader(List<Customer> customers) {
    final totalSpent = customers.fold(0.0, (sum, c) => sum + c.totalSpent);
    final totalUdhaar = customers.fold(0.0, (sum, c) => sum + c.creditBalance);
    final totalPoints = customers.fold(0.0, (sum, c) => sum + c.loyaltyPoints);

    return Row(
      children: [
        _KpiMiniCard(label: 'Total Customers', value: customers.length.toString(), icon: Icons.people_rounded, color: AppColors.primary),
        const SizedBox(width: 16),
        _KpiMiniCard(label: 'Total Revenue', value: '₹${totalSpent.toStringAsFixed(0)}', icon: Icons.payments_rounded, color: AppColors.success),
        const SizedBox(width: 16),
        _KpiMiniCard(label: 'Outstanding Udhaar', value: '₹${totalUdhaar.toStringAsFixed(0)}', icon: Icons.account_balance_wallet_rounded, color: AppColors.error),
        const SizedBox(width: 16),
        _KpiMiniCard(label: 'Loyalty Points', value: totalPoints.toStringAsFixed(0), icon: Icons.card_giftcard_rounded, color: Colors.purple),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: const InputDecoration(
          hintText: 'Search by name, phone or address...',
          prefixIcon: Icon(Icons.search_rounded, size: 20),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: AppColors.background,
      child: Row(
        children: const [
          _TH('Customer Name', flex: 3),
          _TH('Contact Info', flex: 2),
          _TH('Udhaar (Credit)', flex: 2),
          _TH('Loyalty / Points', flex: 2),
          _TH('Visits', flex: 1),
          _TH('Actions', flex: 2, align: TextAlign.end),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_rounded, size: 64, color: Colors.grey[200]),
          const SizedBox(height: 16),
          Text('No customers found', style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, WidgetRef ref, {Customer? customer}) {
    final nameCtrl = TextEditingController(text: customer?.name);
    final phoneCtrl = TextEditingController(text: customer?.phone);
    final emailCtrl = TextEditingController(text: customer?.email);
    final addrCtrl = TextEditingController(text: customer?.address);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(customer == null ? 'New Customer' : 'Edit Profile', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 480,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(label: 'FULL NAME', controller: nameCtrl, hint: 'e.g. John Doe', validator: (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                AppTextField(label: 'PHONE NUMBER', controller: phoneCtrl, hint: 'e.g. 9876543210', keyboardType: TextInputType.phone, validator: (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                AppTextField(label: 'EMAIL ADDRESS', controller: emailCtrl, hint: 'e.g. john@email.com'),
                const SizedBox(height: 16),
                AppTextField(label: 'FULL ADDRESS', controller: addrCtrl, hint: 'e.g. 123, Main St, Chennai'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final c = Customer(
                  id: customer?.id ?? '',
                  name: nameCtrl.text,
                  phone: phoneCtrl.text,
                  email: emailCtrl.text.isEmpty ? null : emailCtrl.text,
                  address: addrCtrl.text.isEmpty ? null : addrCtrl.text,
                  totalSpent: customer?.totalSpent ?? 0,
                  creditBalance: customer?.creditBalance ?? 0,
                  loyaltyPoints: customer?.loyaltyPoints ?? 0,
                  visitCount: customer?.visitCount ?? 0,
                  lastVisit: customer?.lastVisit ?? DateTime.now(),
                  createdAt: customer?.createdAt ?? DateTime.now(),
                );
                if (customer == null) ref.read(customerProvider.notifier).addCustomer(c);
                else ref.read(customerProvider.notifier).updateCustomer(c);
                Navigator.pop(ctx);
              }
            },
            child: Text(customer == null ? 'Register' : 'Save Changes'),
          ),
        ],
      ),
    );
  }

  void _showSettleDialog(BuildContext context, WidgetRef ref, Customer customer) {
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Settle Udhaar - ${customer.name}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Outstanding: ₹${customer.creditBalance.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.error)),
            const SizedBox(height: 24),
            AppTextField(label: 'SETTLEMENT AMOUNT', controller: amountCtrl, hint: 'Enter amount paid', keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text) ?? 0;
              if (amt > 0) {
                final updated = customer.copyWith(creditBalance: customer.creditBalance - amt);
                ref.read(customerProvider.notifier).updateCustomer(updated);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment of ₹$amt settled for ${customer.name}'), backgroundColor: AppColors.success));
              }
            },
            child: const Text('Settle Payment'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Customer customer) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove Customer?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.error)),
        content: Text('This will delete all records for ${customer.name}. This action is permanent.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              ref.read(customerProvider.notifier).deleteCustomer(customer.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  final Customer customer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSettle;
  const _CustomerRow({required this.customer, required this.onEdit, required this.onDelete, required this.onSettle});

  @override
  Widget build(BuildContext context) {
    String tier = 'SILVER';
    Color tierColor = Colors.grey;
    if (customer.totalSpent > 15000) {
      tier = 'PLATINUM';
      tierColor = const Color(0xFF6366F1);
    } else if (customer.totalSpent > 5000) {
      tier = 'GOLD';
      tierColor = const Color(0xFFF59E0B);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 3, 
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.secondary.withOpacity(0.1),
                  child: Text(customer.name[0].toUpperCase(), style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(customer.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(width: 8),
                          _TierBadge(label: tier, color: tierColor),
                        ],
                      ),
                      if (customer.address != null) Text(customer.address!, style: TextStyle(fontSize: 11, color: AppColors.textMuted), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            )
          ),
          Expanded(flex: 2, child: Text(customer.phone, style: TextStyle(color: AppColors.textSecondary, fontSize: 13))),
          Expanded(
            flex: 2, 
            child: Row(
              children: [
                Text('₹${customer.creditBalance.toStringAsFixed(0)}', 
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    color: customer.creditBalance > 0 ? AppColors.error : AppColors.success,
                    fontSize: 14,
                  ),
                ),
                if (customer.creditBalance > 0) IconButton(icon: const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppColors.success), onPressed: onSettle),
              ],
            )
          ),
          Expanded(
            flex: 2, 
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${customer.loyaltyPoints.toStringAsFixed(0)} pts', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
                Text('Spent: ₹${customer.totalSpent.toStringAsFixed(0)}', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
              ],
            )
          ),
          Expanded(flex: 1, child: _CountBadge(count: customer.visitCount)),
          Expanded(flex: 2, child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(icon: const Icon(Icons.edit_note_rounded, size: 22, color: Colors.blue), onPressed: onEdit),
              IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 22), onPressed: onDelete),
            ],
          )),
        ],
      ),
    );
  }
}

class _TierBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _TierBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: color.withOpacity(0.3))),
      child: Text(label, style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;
  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
        child: Text(count.toString(), style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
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

class _KpiMiniCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _KpiMiniCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20)),
                Text(label, style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        minimumSize: const Size(0, 44),
      ),
    );
  }
}
