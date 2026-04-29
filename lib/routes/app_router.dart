import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_managment_system/features/license/presentation/screens/license_check_screen.dart';
import 'package:shop_managment_system/features/auth/presentation/screens/login_screen.dart';
import 'package:shop_managment_system/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:shop_managment_system/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:shop_managment_system/features/billing/presentation/screens/billing_screen.dart';
import 'package:shop_managment_system/features/reports/presentation/screens/reports_screen.dart';
import 'package:shop_managment_system/features/settings/presentation/screens/settings_screen.dart';
import 'package:shop_managment_system/features/customers/presentation/screens/customers_screen.dart';
import 'package:shop_managment_system/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:shop_managment_system/features/staff/presentation/screens/staff_management_screen.dart';
import 'package:shop_managment_system/features/hardware/presentation/screens/hardware_hub_screen.dart';
import 'package:shop_managment_system/features/license/presentation/providers/license_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final licenseNotifier = ref.watch(licenseControllerProvider.notifier);

  return GoRouter(
    initialLocation: '/',
    // ── AUTH GUARD: redirect to / if license is not valid ─────────────────
    redirect: (context, state) {
      final licenseState = ref.read(licenseControllerProvider);
      final isValid = licenseState.status == LicenseStatus.valid;
      final isChecking = licenseState.status == LicenseStatus.checking;

      final isAtRoot = state.matchedLocation == '/';
      final isAtLogin = state.matchedLocation == '/login';
      final isAtDashboard = state.matchedLocation.startsWith('/dashboard');

      // Still validating — stay at root (shows loading screen)
      if (isChecking) return isAtRoot ? null : '/';

      // Not authenticated + trying to access dashboard → redirect to root
      if (!isValid && isAtDashboard) return '/';

      // Authenticated + at root → go to dashboard
      if (isValid && isAtRoot) return '/dashboard';

      return null; // No redirect needed
    },
    refreshListenable: GoRouterRefreshStream(
      ref.watch(licenseControllerProvider.notifier).stream,
    ),
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LicenseCheckScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const ShopLoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
        routes: [
          GoRoute(
            path: 'inventory',
            builder: (context, state) => const InventoryScreen(),
          ),
          GoRoute(
            path: 'billing',
            builder: (context, state) => const BillingScreen(),
          ),
          GoRoute(
            path: 'reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: 'customers',
            builder: (context, state) => const CustomersScreen(),
          ),
          GoRoute(
            path: 'expenses',
            builder: (context, state) => const ExpensesScreen(),
          ),
          GoRoute(
            path: 'staff',
            builder: (context, state) => const StaffManagementScreen(),
          ),
          GoRoute(
            path: 'hardware',
            builder: (context, state) => const HardwareHubScreen(),
          ),
        ],
      ),
    ],
  );
});

// ── Bridges GoRouter refresh with Riverpod notifier stream ────────────────
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.listen((_) => notifyListeners());
  }
}
