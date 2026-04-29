import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:shop_managment_system/core/services/local_db_service.dart';

// ─── Entity ─────────────────────────────────────────────────────────────────
class Expense {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final String? description;
  final String? receiptUrl;
  final bool isRecurring;

  Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.description,
    this.receiptUrl,
    this.isRecurring = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'date': date.toIso8601String(),
        'description': description,
        'receiptUrl': receiptUrl,
        'isRecurring': isRecurring,
      };

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      category: map['category'] ?? 'General',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      description: map['description'],
      receiptUrl: map['receiptUrl'],
      isRecurring: map['isRecurring'] ?? false,
    );
  }
}

// ─── State ──────────────────────────────────────────────────────────────────
class ExpenseState {
  final List<Expense> expenses;
  final bool isLoading;
  final String? error;

  const ExpenseState({
    this.expenses = const [],
    this.isLoading = false,
    this.error,
  });

  ExpenseState copyWith({
    List<Expense>? expenses,
    bool? isLoading,
    String? error,
  }) {
    return ExpenseState(
      expenses: expenses ?? this.expenses,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────
final expenseProvider = StateNotifierProvider<ExpenseNotifier, ExpenseState>((ref) {
  return ExpenseNotifier();
});

class ExpenseNotifier extends StateNotifier<ExpenseState> {
  ExpenseNotifier() : super(const ExpenseState()) {
    loadExpenses();
  }

  static const String _boxName = 'expenses_box';
  final _uuid = const Uuid();

  Future<void> loadExpenses() async {
    state = state.copyWith(isLoading: true);
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      final expenses = box.values
          .where((e) => e is Map)
          .map((e) => Expense.fromMap(Map<String, dynamic>.from(e)))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      state = state.copyWith(expenses: expenses, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addExpense(Expense expense) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      final e = Expense(
        id: _uuid.v4(),
        title: expense.title,
        category: expense.category,
        amount: expense.amount,
        date: expense.date,
        description: expense.description,
        receiptUrl: expense.receiptUrl,
        isRecurring: expense.isRecurring,
      );
      await box.put(e.id, e.toMap());
      await loadExpenses();
    } catch (err) {
      state = state.copyWith(error: err.toString());
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      await box.delete(id);
      await loadExpenses();
    } catch (err) {
      state = state.copyWith(error: err.toString());
    }
  }

  double getTotalInPeriod(DateTime start, DateTime end) {
    return state.expenses
        .where((e) => e.date.isAfter(start) && e.date.isBefore(end))
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}
