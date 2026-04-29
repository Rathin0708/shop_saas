import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_managment_system/features/license/presentation/providers/license_provider.dart';
import 'package:shop_managment_system/features/auth/presentation/screens/login_screen.dart';
import 'package:shop_managment_system/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';

class LicenseCheckScreen extends ConsumerWidget {
  const LicenseCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final licenseState = ref.watch(licenseControllerProvider);

    switch (licenseState.status) {
      case LicenseStatus.checking:
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                const SizedBox(height: 24),
                const Text('Validating License...', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      
      case LicenseStatus.valid:
        return const DashboardScreen();
      
      case LicenseStatus.expired:
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded, size: 64, color: AppColors.error),
                const SizedBox(height: 24),
                const Text('License Expired', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Please contact the SaaS administrator to renew.'),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => ref.read(licenseControllerProvider.notifier).checkLocalLicense(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case LicenseStatus.none:
      case LicenseStatus.unauthorized:
      default:
        return const ShopLoginScreen();
    }
  }
}
