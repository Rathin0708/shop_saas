import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_managment_system/core/services/local_db_service.dart';
import 'package:shop_managment_system/features/inventory/domain/entities/product.dart';

class InventoryState {
  final List<Product> products;
  final bool isLoading;
  final String? error;

  InventoryState({
    this.products = const [],
    this.isLoading = false,
    this.error,
  });

  InventoryState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
  }) {
    return InventoryState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

final inventoryProvider = StateNotifierProvider<InventoryNotifier, InventoryState>((ref) {
  return InventoryNotifier();
});

class InventoryNotifier extends StateNotifier<InventoryState> {
  InventoryNotifier() : super(InventoryState()) {
    loadProducts();
  }

  static const String _productsBoxName = 'products_box';

  Future<void> loadProducts() async {
    state = state.copyWith(isLoading: true);
    try {
      final box = await LocalDbService.openEncryptedBox(_productsBoxName);
      final products = box.values.map((e) => Product.fromMap(Map<String, dynamic>.from(e))).toList();
      state = state.copyWith(products: products, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_productsBoxName);
      await box.put(product.id, product.toMap());
      await loadProducts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_productsBoxName);
      await box.put(product.id, product.toMap());
      await loadProducts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_productsBoxName);
      await box.delete(id);
      await loadProducts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}
