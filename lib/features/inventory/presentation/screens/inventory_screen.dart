import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:shop_managment_system/features/settings/presentation/providers/settings_provider.dart';
import 'package:shop_managment_system/features/inventory/domain/entities/product.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';
import 'package:shop_managment_system/core/utils/inventory_importer.dart';
import 'package:shop_managment_system/core/services/barcode_service.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inventoryState = ref.watch(inventoryProvider);
    final settings = ref.watch(settingsProvider);

    final filteredProducts = inventoryState.products.where((p) {
      final query = _searchController.text.toLowerCase();
      return p.name.toLowerCase().contains(query) || 
             p.category.toLowerCase().contains(query) ||
             (p.barcode?.toLowerCase().contains(query) ?? false);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Stock Manager', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          _ActionButton(
            label: 'Bulk Import', 
            icon: Icons.upload_file_rounded, 
            color: Colors.teal,
            onTap: () async {
              final products = await InventoryImporter.pickAndParse();
              if (products.isNotEmpty) {
                for (var p in products) {
                  ref.read(inventoryProvider.notifier).addProduct(p);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Successfully imported ${products.length} products!'), backgroundColor: AppColors.success)
                );
              }
            },
          ),
          const SizedBox(width: 12),
          _ActionButton(
            label: 'Add Product', 
            icon: Icons.add_rounded, 
            color: AppColors.primary,
            onTap: () => _showAddProductDialog(context, ref),
          ),
          const SizedBox(width: 24),
        ],
      ),
      body: inventoryState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  // ─── SEARCH & STATS HEADER ────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: AppColors.softShadow,
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Search by name, category or barcode...',
                              prefixIcon: Icon(Icons.search_rounded),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      _miniStat(
                        label: 'Total Items', 
                        value: inventoryState.products.length.toString(), 
                        color: AppColors.primary
                      ),
                      const SizedBox(width: 16),
                      _miniStat(
                        label: 'Low Stock', 
                        value: inventoryState.products.where((p) => p.stockQuantity < 10).length.toString(), 
                        color: AppColors.error
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // ─── INVENTORY TABLE ──────────────────────────────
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
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            color: AppColors.background,
                            child: Row(
                              children: [
                                _HeaderCell('Product Info', flex: 4),
                                _HeaderCell('Category', flex: 2),
                                _HeaderCell('Pricing', flex: 2),
                                _HeaderCell('Status', flex: 2),
                                _HeaderCell('Actions', flex: 2, align: TextAlign.end),
                              ],
                            ),
                          ),
                          Expanded(
                            child: filteredProducts.isEmpty
                                ? const Center(child: Text('No products matching your search.'))
                                : ListView.separated(
                                    itemCount: filteredProducts.length,
                                    separatorBuilder: (context, index) => Divider(height: 1, color: Colors.black.withOpacity(0.05)),
                                    itemBuilder: (context, index) {
                                      final product = filteredProducts[index];
                                      final isLowStock = product.stockQuantity < 10;
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 4,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                                  if (product.barcode != null)
                                                    Text(product.barcode!, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                                ],
                                              ),
                                            ),
                                            Expanded(flex: 2, child: _chip(product.category)),
                                            Expanded(
                                              flex: 2,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text('S: ${settings.currencySymbol}${product.sellingPrice}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                                  Text('P: ${settings.currencySymbol}${product.purchasePrice}', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 8, height: 8,
                                                    decoration: BoxDecoration(
                                                      color: isLowStock ? AppColors.error : AppColors.success,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '${product.stockQuantity} in stock',
                                                    style: TextStyle(
                                                      color: isLowStock ? AppColors.error : AppColors.textPrimary,
                                                      fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.end,
                                                children: [
                                                  _iconBtn(Icons.qr_code_2_rounded, Colors.orange, () => BarcodeService.printLabel(product), 'Barcode'),
                                                  _iconBtn(Icons.edit_rounded, Colors.blue, () => _showAddProductDialog(context, ref, product: product), 'Edit'),
                                                  _iconBtn(Icons.delete_outline_rounded, Colors.red, () => _showDeleteConfirm(context, ref, product), 'Delete'),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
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

  Widget _miniStat({required String label, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          Text(value, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon, color: color.withOpacity(0.8), size: 20),
        onPressed: onTap,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      ),
    );
  }

  void _showAddProductDialog(BuildContext context, WidgetRef ref, {Product? product}) {
    final isEdit = product != null;
    final nameController = TextEditingController(text: product?.name);
    final categoryController = TextEditingController(text: product?.category);
    final purchasePriceController = TextEditingController(text: product?.purchasePrice.toString());
    final sellingPriceController = TextEditingController(text: product?.sellingPrice.toString());
    final stockController = TextEditingController(text: product?.stockQuantity.toString());
    final barcodeController = TextEditingController(text: product?.barcode);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Update Product' : 'Create New Product', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(label: 'Product Name', controller: nameController, hint: 'e.g. Classic T-Shirt'),
                const SizedBox(height: 16),
                AppTextField(label: 'Category', controller: categoryController, hint: 'e.g. Clothing'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: AppTextField(label: 'Purchase Cost', controller: purchasePriceController, keyboardType: TextInputType.number)),
                    const SizedBox(width: 16),
                    Expanded(child: AppTextField(label: 'Selling Price', controller: sellingPriceController, keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: AppTextField(label: 'Stock Quantity', controller: stockController, keyboardType: TextInputType.number)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(child: AppTextField(label: 'Barcode', controller: barcodeController, hint: 'Auto or Scan')),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.auto_fix_high_rounded, color: AppColors.primary),
                            onPressed: () => barcodeController.text = BarcodeService.generateBarcode(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newProduct = Product(
                id: isEdit ? product.id : DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameController.text,
                category: categoryController.text,
                purchasePrice: double.tryParse(purchasePriceController.text) ?? 0.0,
                sellingPrice: double.tryParse(sellingPriceController.text) ?? 0.0,
                stockQuantity: int.tryParse(stockController.text) ?? 0,
                barcode: barcodeController.text.isEmpty ? null : barcodeController.text,
              );

              if (isEdit) {
                ref.read(inventoryProvider.notifier).updateProduct(newProduct);
              } else {
                ref.read(inventoryProvider.notifier).addProduct(newProduct);
              }
              Navigator.pop(context);
            },
            child: Text(isEdit ? 'Save Changes' : 'Create Product'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, WidgetRef ref, Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Product', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.error)),
        content: Text('Are you sure you want to permanently delete "${product.name}"? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep it')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              ref.read(inventoryProvider.notifier).deleteProduct(product.id);
              Navigator.pop(context);
            },
            child: const Text('Delete Product'),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String title;
  final int flex;
  final TextAlign align;
  const _HeaderCell(this.title, {required this.flex, this.align = TextAlign.start});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        title.toUpperCase(), 
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.textMuted, letterSpacing: 1),
        textAlign: align,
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
