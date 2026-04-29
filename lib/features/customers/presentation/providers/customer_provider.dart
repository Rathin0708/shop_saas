import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:shop_managment_system/core/services/local_db_service.dart';
import 'package:shop_managment_system/features/customers/domain/entities/customer.dart';

// ─── State ──────────────────────────────────────────────────────────────────
class CustomerState {
  final List<Customer> customers;
  final bool isLoading;
  final String? error;

  const CustomerState({
    this.customers = const [],
    this.isLoading = false,
    this.error,
  });

  CustomerState copyWith({
    List<Customer>? customers,
    bool? isLoading,
    String? error,
  }) {
    return CustomerState(
      customers: customers ?? this.customers,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────
final customerProvider =
    StateNotifierProvider<CustomerNotifier, CustomerState>((ref) {
  return CustomerNotifier();
});

class CustomerNotifier extends StateNotifier<CustomerState> {
  CustomerNotifier() : super(const CustomerState()) {
    loadCustomers();
  }

  static const String _boxName = 'customers_box';
  final _uuid = const Uuid();

  Future<void> loadCustomers() async {
    state = state.copyWith(isLoading: true);
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      final customers = box.values
          .where((e) => e is Map)
          .map((e) => Customer.fromMap(Map<String, dynamic>.from(e)))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = state.copyWith(customers: customers, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addCustomer(Customer customer) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      final c = Customer(
        id: _uuid.v4(),
        name: customer.name,
        phone: customer.phone,
        email: customer.email,
        address: customer.address,
        createdAt: DateTime.now(),
        lastVisit: DateTime.now(),
      );
      await box.put(c.id, c.toMap());
      await loadCustomers();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateCustomer(Customer customer) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      await box.put(customer.id, customer.toMap());
      await loadCustomers();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      await box.delete(id);
      await loadCustomers();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Called when a bill is checked out — updates purchase history and credit balance
  Future<void> recordPurchase(String phone, double amount, {bool isCredit = false}) async {
    final existing = state.customers.where((c) => c.phone == phone).firstOrNull;
    if (existing != null) {
      final pointsEarned = amount / 100; // 1 point per 100 INR
      await updateCustomer(existing.copyWith(
        totalSpent: existing.totalSpent + amount,
        visitCount: existing.visitCount + 1,
        creditBalance: isCredit ? existing.creditBalance + amount : existing.creditBalance,
        loyaltyPoints: existing.loyaltyPoints + pointsEarned,
        lastVisit: DateTime.now(),
      ));
    }
  }

  List<Customer> search(String query) {
    if (query.isEmpty) return state.customers;
    final q = query.toLowerCase();
    return state.customers
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.phone.contains(q) ||
            (c.address?.toLowerCase().contains(q) ?? false))
        .toList();
  }
}
