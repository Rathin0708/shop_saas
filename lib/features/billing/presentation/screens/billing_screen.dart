import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/features/billing/presentation/providers/billing_provider.dart';
import 'package:shop_managment_system/features/billing/presentation/widgets/billing_widgets.dart';
import 'package:shop_managment_system/features/billing/presentation/widgets/dynamic_billing_components.dart';
import 'package:shop_managment_system/features/billing/domain/entities/billing_config.dart';
import 'package:shop_managment_system/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:shop_managment_system/features/settings/presentation/providers/settings_provider.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';
import 'package:shop_managment_system/core/widgets/error_boundary.dart';
import 'package:shop_managment_system/core/utils/chart_error_zone.dart';
import 'package:shop_managment_system/core/services/invoice_service.dart';
import 'package:shop_managment_system/core/services/whatsapp_service.dart';
import 'package:shop_managment_system/features/billing/presentation/widgets/service_details_form.dart';

class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key});

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> with SafeDisposeMixin, AggressiveChartErrorMixin {
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _selectedPaymentMethod = 'Cash';
  InvoiceFormat _selectedFormat = InvoiceFormat.roll80;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // Keyboard shortcut handler
  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.f12) {
        _handleCheckout();
      } else if (event.logicalKey == LogicalKeyboardKey.escape) {
        _searchController.clear();
        _searchFocusNode.requestFocus();
      } else if (event.logicalKey == LogicalKeyboardKey.f2) {
        _searchFocusNode.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final billingState = ref.watch(billingProvider);
    final inventoryState = ref.watch(inventoryProvider);
    final settings = ref.watch(settingsProvider);
    final config = billingState.config;

    if (config == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final filteredProducts = inventoryState.products.where((p) {
      final query = _searchController.text.toLowerCase();
      return p.name.toLowerCase().contains(query) || (p.barcode?.contains(query) ?? false);
    }).toList();

    return ErrorBoundary(
      child: KeyboardListener(
        focusNode: FocusNode(),
        onKeyEvent: _handleKeyEvent,
        child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          title: Text(
            '${config.shopType.replaceAll('_', ' ').toUpperCase()} POS', 
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 1)
          ),
          elevation: 0,
          actions: [
            _ShortcutChip(label: 'F2', action: 'Search'),
            _ShortcutChip(label: 'F12', action: 'Checkout'),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.history_rounded, color: AppColors.textSecondary), 
              onPressed: () => _showHistory(context, billingState)
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: Row(
          children: [
            // ─── LEFT: CATALOG & SEARCH ─────────────────────────
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchHeader(config),
                    const SizedBox(height: 24),
                    Expanded(
                      child: inventoryState.isLoading 
                        ? const Center(child: CircularProgressIndicator())
                        : _buildCatalog(filteredProducts, settings, config),
                    ),
                  ],
                ),
              ),
            ),
            
            // ─── RIGHT: CHECKOUT PANEL ──────────────────────────
            Container(
              width: 480,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 30, offset: const Offset(-5, 0)),
                ],
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(title: 'Customer Details'),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: AppTextField(label: 'Name', controller: _customerNameController, hint: 'Optional')),
                              const SizedBox(width: 12),
                              Expanded(child: AppTextField(label: 'Phone', controller: _customerPhoneController, hint: 'Optional')),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Bill-level Dynamic Fields
                          if (config.features['tableNumber'] == true)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: AppTextField(
                                label: 'Table Number', 
                                hint: 'e.g. T-10',
                                onChanged: (v) => {},
                              ),
                            ),
                          
                          _SectionTitle(title: 'Order Summary'),
                          const SizedBox(height: 12),
                          if (billingState.currentItems.isEmpty)
                            _buildEmptyCart()
                          else
                            _buildCart(billingState, config),
                          
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Divider(height: 1, color: Colors.black12),
                          ),
                          
                          if (config.logic.extraCharges.isNotEmpty) ...[
                            _SectionTitle(title: 'Additional Charges'),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: config.logic.extraCharges.map((charge) => SizedBox(
                                width: 140,
                                child: TextFormField(
                                  initialValue: billingState.extraChargesValues[charge]?.toString() ?? '0.0',
                                  decoration: InputDecoration(
                                    labelText: charge, 
                                    prefixText: settings.currencySymbol, 
                                    isDense: true,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  style: const TextStyle(fontSize: 14),
                                  keyboardType: TextInputType.number,
                                  onChanged: (v) => ref.read(billingProvider.notifier).updateExtraCharge(charge, double.tryParse(v) ?? 0.0),
                                ),
                              )).toList(),
                            ),
                            const SizedBox(height: 24),
                          ],

                          PaymentSection(
                            selectedMethod: _selectedPaymentMethod,
                            onPaymentMethodSelected: (m) => setState(() => _selectedPaymentMethod = m),
                          ),
                          const SizedBox(height: 24),

                          _SectionTitle(title: 'Preferences'),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              if (config.features['discount'] == true)
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    decoration: InputDecoration(
                                      labelText: 'Discount %',
                                      prefixIcon: const Icon(Icons.percent, size: 16),
                                      hintText: '0.0',
                                      isDense: true,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    keyboardType: TextInputType.number,
                                    onChanged: (v) => ref.read(billingProvider.notifier).setDiscount(double.tryParse(v) ?? 0.0),
                                  ),
                                ),
                              if (config.features['discount'] == true) const SizedBox(width: 12),
                              Expanded(
                                flex: 3,
                                child: DropdownButtonFormField<InvoiceFormat>(
                                  value: _selectedFormat,
                                  decoration: InputDecoration(
                                    labelText: 'Print Format',
                                    isDense: true,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  items: InvoiceFormat.values.map((f) => DropdownMenuItem(
                                    value: f, 
                                    child: Text(f == InvoiceFormat.roll80 ? 'Thermal (80mm)' : 'Standard (A4)')
                                  )).toList(),
                                  onChanged: (v) => setState(() => _selectedFormat = v!),
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 32),
                          BillSummaryWidget(
                            subtotal: billingState.subtotal,
                            discount: billingState.discountAmount,
                            extraCharges: billingState.extraChargesValues,
                            tax: billingState.taxAmount,
                            total: billingState.total,
                            currency: settings.currencySymbol,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Special Service Details (only for service centers)
                  if (billingState.config?.shopType == 'service_center') ...[
                    const ServiceDetailsForm(),
                    const SizedBox(height: 32),
                  ],

                  // Checkout Action
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Colors.black.withOpacity(0.05))),
                    ),
                    child: PrimaryButton(
                      text: 'COMPLETE CHECKOUT (F12)',
                      icon: Icons.check_circle_rounded,
                      onPressed: billingState.currentItems.isEmpty ? null : _handleCheckout,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSearchHeader(BillingConfig config) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(16), 
        boxShadow: AppColors.softShadow,
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (v) => setState(() {}),
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          hintText: config.features['barcode'] == true ? 'Scan barcode or type name...' : 'Find products or services...',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          icon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 28),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear_rounded),
            onPressed: () {
              _searchController.clear();
              setState(() {});
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCatalog(List<dynamic> products, dynamic settings, BillingConfig config) {
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('No items found matching your search', style: TextStyle(color: Colors.grey[400], fontSize: 16)),
          ],
        ),
      );
    }

    if (config.layout == 'quick') {
      return ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) => _QuickItemButton(
          product: products[index],
          currency: settings.currencySymbol,
          onTap: () => ref.read(billingProvider.notifier).addItem(products[index]),
        ),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1.1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.black.withOpacity(0.05)),
          ),
          child: InkWell(
            onTap: () => ref.read(billingProvider.notifier).addItem(product),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${settings.currencySymbol}${product.sellingPrice}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(4)),
                        child: Text('${product.stockQuantity}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCart(BillingState state, BillingConfig config) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.currentItems.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = state.currentItems[index];
        return BillingItemRow(
          item: item,
          config: config,
          onRemove: () => ref.read(billingProvider.notifier).updateQuantity(item.productId, 0),
          onQuantityChanged: (qty) => ref.read(billingProvider.notifier).updateQuantity(item.productId, qty),
          onDataChanged: (key, val) => ref.read(billingProvider.notifier).updateItemData(item.productId, {key: val}),
        );
      },
    );
  }

  Widget _buildEmptyCart() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background, 
        borderRadius: BorderRadius.circular(16), 
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Icon(Icons.shopping_basket_rounded, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text('EMPTY CART', style: GoogleFonts.outfit(color: Colors.grey[400], fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 12)),
        ],
      ),
    );
  }

  void _handleCheckout() async {
    final bill = await ref.read(billingProvider.notifier).checkout(
      customerName: _customerNameController.text.trim(),
      customerPhone: _customerPhoneController.text.trim(),
      paymentMethod: _selectedPaymentMethod,
    );

    if (bill != null && mounted) {
      _customerNameController.clear();
      _customerPhoneController.clear();
      _searchController.clear();
      _searchFocusNode.requestFocus();
      InvoiceService.generateAndPrint(bill, ref.read(settingsProvider), format: _selectedFormat);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 12),
              const Text('Transaction completed successfully!'),
            ],
          ),
          action: bill.customerPhone != null && bill.customerPhone!.isNotEmpty 
            ? SnackBarAction(
                label: 'WHATSAPP', 
                textColor: Colors.white,
                onPressed: () => WhatsAppService.shareInvoice(bill, shopName: ref.read(settingsProvider).shopName),
              )
            : null,
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        )
      );
    }
  }

  void _showHistory(BuildContext context, BillingState state) {
    final settings = ref.read(settingsProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('TRANSACTION HISTORY', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: state.history.isEmpty 
                ? const Center(child: Text('No transactions yet.'))
                : ListView.separated(
                    itemCount: state.history.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final bill = state.history[state.history.length - 1 - index];
                      return ListTile(
                        leading: CircleAvatar(backgroundColor: AppColors.background, child: const Icon(Icons.receipt_rounded, color: AppColors.primary)),
                        title: Text(bill.id, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(bill.createdAt.toString().substring(0, 16)),
                        trailing: Text('${settings.currencySymbol}${bill.totalAmount.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
                        onTap: () => InvoiceService.generateAndPrint(bill, settings),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(), 
      style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1.2)
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  final String label;
  final String action;
  const _ShortcutChip({required this.label, required this.action});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 11)),
          const SizedBox(width: 6),
          Text(action, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

class _QuickItemButton extends StatelessWidget {
  final dynamic product;
  final String currency;
  final VoidCallback onTap;

  const _QuickItemButton({required this.product, required this.currency, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textPrimary,
          side: BorderSide(color: Colors.black.withOpacity(0.05)),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onTap,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(product.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
            Text('$currency${product.sellingPrice}', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}
