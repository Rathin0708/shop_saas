import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:shop_managment_system/core/services/local_db_service.dart';

enum StaffRole { owner, manager, staff }

class StaffMember {
  final String id;
  final String name;
  final String email;
  final String password;
  final StaffRole role;
  final List<String> permissions;
  final double commissionRate; // % of sale
  final double totalSales;
  final double earnedCommission;

  StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.permissions = const [],
    this.commissionRate = 0.0,
    this.totalSales = 0.0,
    this.earnedCommission = 0.0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
        'role': role.index,
        'permissions': permissions,
        'commissionRate': commissionRate,
        'totalSales': totalSales,
        'earnedCommission': earnedCommission,
      };

  factory StaffMember.fromMap(Map<String, dynamic> map) {
    return StaffMember(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      role: StaffRole.values[map['role'] ?? 2],
      permissions: List<String>.from(map['permissions'] ?? []),
      commissionRate: (map['commissionRate'] as num?)?.toDouble() ?? 0.0,
      totalSales: (map['totalSales'] as num?)?.toDouble() ?? 0.0,
      earnedCommission: (map['earnedCommission'] as num?)?.toDouble() ?? 0.0,
    );
  }

  StaffMember copyWith({
    String? name,
    String? email,
    String? password,
    StaffRole? role,
    List<String>? permissions,
    double? commissionRate,
    double? totalSales,
    double? earnedCommission,
  }) {
    return StaffMember(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      commissionRate: commissionRate ?? this.commissionRate,
      totalSales: totalSales ?? this.totalSales,
      earnedCommission: earnedCommission ?? this.earnedCommission,
    );
  }

  bool hasPermission(String p) => role == StaffRole.owner || permissions.contains(p);
}

class StaffState {
  final List<StaffMember> staff;
  final StaffMember? currentStaff;
  final bool isLoading;
  final String? error;

  const StaffState({
    this.staff = const [],
    this.currentStaff,
    this.isLoading = false,
    this.error,
  });

  StaffState copyWith({
    List<StaffMember>? staff,
    StaffMember? currentStaff,
    bool? isLoading,
    String? error,
  }) {
    return StaffState(
      staff: staff ?? this.staff,
      currentStaff: currentStaff ?? this.currentStaff,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final staffProvider = StateNotifierProvider<StaffNotifier, StaffState>((ref) {
  return StaffNotifier();
});

class StaffNotifier extends StateNotifier<StaffState> {
  StaffNotifier() : super(const StaffState()) {
    loadStaff();
  }

  static const String _boxName = 'staff_box';
  final _uuid = const Uuid();

  Future<void> loadStaff() async {
    state = state.copyWith(isLoading: true);
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      final list = box.values
          .where((e) => e is Map)
          .map((e) => StaffMember.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      state = state.copyWith(staff: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addStaff(StaffMember member) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      final m = StaffMember(
        id: _uuid.v4(),
        name: member.name,
        email: member.email,
        password: member.password,
        role: member.role,
        permissions: member.permissions,
      );
      await box.put(m.id, m.toMap());
      await loadStaff();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateStaff(StaffMember member) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      await box.put(member.id, member.toMap());
      await loadStaff();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteStaff(String id) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_boxName);
      await box.delete(id);
      await loadStaff();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void loginStaff(String email, String password) {
    final member = state.staff.firstWhere(
      (s) => s.email == email && s.password == password,
      orElse: () => throw Exception('Invalid credentials'),
    );
    state = state.copyWith(currentStaff: member);
  }

  void logoutStaff() {
    state = state.copyWith(currentStaff: null);
  }

  Future<void> recordSale(String staffId, double amount) async {
    final staff = state.staff.where((s) => s.id == staffId).firstOrNull;
    if (staff != null) {
      final commission = (amount * staff.commissionRate) / 100;
      final updated = staff.copyWith(
        totalSales: staff.totalSales + amount,
        earnedCommission: staff.earnedCommission + commission,
      );
      await updateStaff(updated);
    }
  }
}
