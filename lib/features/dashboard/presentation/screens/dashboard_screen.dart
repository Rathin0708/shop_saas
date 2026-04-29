import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/features/license/presentation/providers/license_provider.dart';
import 'package:shop_managment_system/features/billing/presentation/providers/billing_provider.dart';
import 'package:shop_managment_system/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:shop_managment_system/features/settings/presentation/providers/settings_provider.dart';
import 'package:shop_managment_system/features/staff/presentation/providers/staff_provider.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';
import 'package:shop_managment_system/core/services/cloud_sync_service.dart';
import 'package:shop_managment_system/core/services/l10n_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final data = ref.read(licenseControllerProvider).licenseData;
      if (data != null && data['shopId'] != null) {
        CloudSyncService.instance.syncToCloud(data['shopId']);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final licenseState = ref.watch(licenseControllerProvider);
    final licenseData = licenseState.licenseData;
    final features = List<String>.from(licenseData?['features'] ?? []);
    
    final billingState = ref.watch(billingProvider);
    final inventoryState = ref.watch(inventoryProvider);
    final settings = ref.watch(settingsProvider);
    final staffState = ref.watch(staffProvider);
    final currentStaff = staffState.currentStaff;
    final l10n = ref.watch(l10nProvider);
    
    bool hasP(String p) {
      if (currentStaff == null) return true;
      return currentStaff.hasPermission(p);
    }

    final today = DateTime.now();
    final todaysSales = billingState.history
        .where((b) => b.createdAt.year == today.year && b.createdAt.month == today.month && b.createdAt.day == today.day)
        .fold(0.0, (sum, b) => sum + b.totalAmount);
    
    final lowStockCount = inventoryState.products.where((p) => p.stockQuantity < 10).length;

    final expiry = licenseData?['expiry'] != null 
        ? (licenseData!['expiry'] is DateTime 
            ? licenseData['expiry'] as DateTime 
            : DateTime.tryParse(licenseData['expiry'].toString()))
        : null;
    
    final daysLeft = expiry != null ? expiry.difference(today).inDays : 999;
    final isExpiringSoon = daysLeft <= 7 && daysLeft >= 0;
    final isExpired = daysLeft < 0;

    return Scaffold(
      body: Row(
        children: [
          // ─── PREMIUM SIDEBAR ──────────────────────────────────
          Container(
            width: 260,
            decoration: const BoxDecoration(
              color: AppColors.sidebarBg,
              boxShadow: [
                BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(5, 0)),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.bolt, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'ShopOS',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white10, height: 1),
                const SizedBox(height: 16),
                _SidebarItem(
                  icon: Icons.dashboard_rounded, 
                  title: l10n.tr('dashboard'), 
                  isSelected: true, 
                  onTap: () => context.go('/dashboard'),
                ),
                if (features.contains('billing'))
                  _SidebarItem(
                    icon: Icons.receipt_long_rounded, 
                    title: l10n.tr('billing'), 
                    onTap: () => context.push('/dashboard/billing'),
                  ),
                if (features.contains('inventory'))
                  _SidebarItem(
                    icon: Icons.inventory_2_rounded, 
                    title: l10n.tr('inventory'), 
                    onTap: () => context.push('/dashboard/inventory'),
                  ),
                if (features.contains('customers') && hasP('customers'))
                  _SidebarItem(icon: Icons.people_alt_rounded, title: l10n.tr('customers'), onTap: () => context.push('/dashboard/customers')),
                if (features.contains('reports') && hasP('reports'))
                  _SidebarItem(
                    icon: Icons.analytics_rounded, 
                    title: l10n.tr('reports'), 
                    onTap: () => context.push('/dashboard/reports'),
                  ),
                if (hasP('expenses'))
                  _SidebarItem(
                    icon: Icons.account_balance_wallet_rounded, 
                    title: l10n.tr('expenses'), 
                    onTap: () => context.push('/dashboard/expenses'),
                  ),
                if (currentStaff == null || currentStaff.role == StaffRole.owner)
                  _SidebarItem(
                    icon: Icons.badge_rounded, 
                    title: l10n.tr('staff'), 
                    onTap: () => context.push('/dashboard/staff'),
                  ),
                _SidebarItem(
                  icon: Icons.print_rounded, 
                  title: l10n.tr('hardware'), 
                  onTap: () => context.push('/dashboard/hardware'),
                ),
                const Spacer(),
                const Divider(color: Colors.white10),
                _SidebarItem(
                  icon: Icons.settings_rounded, 
                  title: l10n.tr('settings'), 
                  onTap: () => context.push('/dashboard/settings'),
                ),
                _SidebarItem(
                  icon: Icons.logout_rounded, 
                  title: l10n.tr('logout'), 
                  onTap: () => _handleLogout(context, ref),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          
          // ─── MAIN CONTENT ─────────────────────────────────────
          Expanded(
            child: Column(
              children: [
                // Premium Top Bar
                Container(
                  height: 80,
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Row(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.shopName,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Welcome back, ${currentStaff?.name ?? 'Admin'}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Universal Search Placeholder
                      Container(
                        width: 300,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const TextField(
                          decoration: InputDecoration(
                            hintText: 'Search anything...',
                            prefixIcon: Icon(Icons.search, size: 20),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.only(top: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      TextButton.icon(
                        onPressed: () => ref.read(l10nProvider.notifier).toggleLanguage(),
                        icon: const Icon(Icons.language, size: 18),
                        label: Text(l10n.lang == Language.en ? 'தமிழ்' : 'English'),
                        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.notifications_none_rounded, color: AppColors.textSecondary),
                      const SizedBox(width: 24),
                      InkWell(
                        onTap: () => _showProfileDialog(context, licenseData),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 2),
                          ),
                          child: const CircleAvatar(
                            backgroundColor: AppColors.primary, 
                            radius: 18,
                            child: Icon(Icons.person, color: Colors.white, size: 20)
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                if (isExpiringSoon || isExpired)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    color: isExpired ? AppColors.error : AppColors.warning,
                    child: Row(
                      children: [
                        Icon(isExpired ? Icons.error_outline : Icons.warning_amber_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isExpired 
                              ? 'YOUR LICENSE HAS EXPIRED. Please renew to continue using all features.'
                              : 'YOUR LICENSE EXPIRES IN $daysLeft DAYS. Please renew soon to avoid service interruption.',
                            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: isExpired ? AppColors.error : AppColors.warning,
                            minimumSize: const Size(120, 36),
                          ),
                          child: const Text('RENEW NOW'),
                        ),
                      ],
                    ),
                  ),
                
                // Dashboard Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Business Insights', style: Theme.of(context).textTheme.displayMedium),
                        const SizedBox(height: 8),
                        Text('Real-time overview of your shop performance', style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 32),
                        
                        Row(
                          children: [
                            _StatCard(
                              title: l10n.tr('total_sales'), 
                              value: '${settings.currencySymbol}${todaysSales.toStringAsFixed(2)}', 
                              icon: Icons.payments_rounded, 
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 24),
                            _StatCard(
                              title: l10n.tr('transactions'), 
                              value: billingState.history.length.toString(), 
                              icon: Icons.receipt_long_rounded, 
                              color: AppColors.info,
                            ),
                            const SizedBox(width: 24),
                            _StatCard(
                              title: l10n.tr('low_stock'), 
                              value: lowStockCount.toString(), 
                              icon: Icons.inventory_2_rounded, 
                              color: lowStockCount > 0 ? AppColors.error : AppColors.success,
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 48),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Operational Mode', style: Theme.of(context).textTheme.titleLarge),
                                Text('Switch business type logic', style: Theme.of(context).textTheme.labelLarge),
                              ],
                            ),
                            TextButton.icon(
                              onPressed: () {}, 
                              icon: const Icon(Icons.help_outline, size: 16),
                              label: const Text('Learn about modes'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 6,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.2,
                          children: [
                            _ShopTypeCard(title: 'Hotel', icon: Icons.restaurant_rounded, type: 'hotel', currentType: billingState.config?.shopType),
                            _ShopTypeCard(title: 'Market', icon: Icons.shopping_basket_rounded, type: 'super_market', currentType: billingState.config?.shopType),
                            _ShopTypeCard(title: 'Service', icon: Icons.computer_rounded, type: 'computer_service', currentType: billingState.config?.shopType),
                            _ShopTypeCard(title: 'Build', icon: Icons.construction_rounded, type: 'construction', currentType: billingState.config?.shopType),
                            _ShopTypeCard(title: 'Mobile', icon: Icons.smartphone_rounded, type: 'mobile_shop', currentType: billingState.config?.shopType),
                            _ShopTypeCard(title: 'Tech', icon: Icons.electrical_services_rounded, type: 'electronics', currentType: billingState.config?.shopType),
                          ],
                        ),
                        
                        const SizedBox(height: 48),
                        Text('Quick Launch', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            if (features.contains('billing'))
                              _QuickActionBtn(
                                icon: Icons.add_rounded, 
                                label: 'New Invoice', 
                                color: AppColors.primary,
                                onTap: () => context.push('/dashboard/billing'),
                              ),
                            if (features.contains('inventory'))
                              _QuickActionBtn(
                                icon: Icons.category_rounded, 
                                label: 'Stock Manager', 
                                color: AppColors.info,
                                onTap: () => context.push('/dashboard/inventory'),
                              ),
                            _QuickActionBtn(
                              icon: Icons.sync_rounded, 
                              label: 'Cloud Sync', 
                              color: Colors.teal,
                              onTap: () {
                                final shopId = licenseData?['shopId'];
                                if (shopId != null) {
                                  CloudSyncService.instance.syncToCloud(shopId);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Synchronization in progress...'),
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    )
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 48),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Activity Log', style: Theme.of(context).textTheme.titleLarge),
                            TextButton(onPressed: () {}, child: const Text('View All')),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.black.withOpacity(0.05)),
                          ),
                          child: billingState.history.isEmpty
                            ? const Padding(padding: EdgeInsets.all(48), child: Center(child: Text('No recent activity recorded.')))
                            : ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: billingState.history.length > 5 ? 5 : billingState.history.length,
                                separatorBuilder: (context, index) => Divider(color: Colors.black.withOpacity(0.05), height: 1),
                                itemBuilder: (context, index) {
                                  final bill = billingState.history[billingState.history.length - 1 - index];
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                    leading: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.receipt_rounded, color: AppColors.primary, size: 20),
                                    ),
                                    title: Text(bill.id, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: Text('${bill.items.length} items • ${bill.createdAt.toString().substring(0, 16)}', style: Theme.of(context).textTheme.bodySmall),
                                    trailing: Text('${settings.currencySymbol}${bill.totalAmount.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary)),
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
        ],
      ),
    );
  }

  void _handleLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sign Out', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to exit? Your local data is safe and synced.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              ref.read(licenseControllerProvider.notifier).logout();
              context.go('/');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context, Map<String, dynamic>? data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Organization Profile', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileInfo(label: 'Shop ID', value: data?['shopId'] ?? 'N/A'),
            _ProfileInfo(label: 'Account', value: data?['email'] ?? 'N/A'),
            _ProfileInfo(label: 'License', value: data?['status']?.toUpperCase() ?? 'ACTIVE'),
            const SizedBox(height: 16),
            const Text('Subscription Expiry', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
            Text(data?['expiry']?.toString().substring(0, 10) ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

class _ProfileInfo extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({required this.icon, required this.title, this.isSelected = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.white60, size: 20),
        title: Text(
          title, 
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : Colors.white70, 
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 14,
          )
        ),
        onTap: onTap,
        tileColor: isSelected ? AppColors.primary.withOpacity(0.2) : null,
      ),
    );
  }
}

class _ShopTypeCard extends ConsumerWidget {
  final String title;
  final IconData icon;
  final String type;
  final String? currentType;

  const _ShopTypeCard({required this.title, required this.icon, required this.type, this.currentType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = currentType == type;
    return InkWell(
      onTap: () {
        ref.read(billingProvider.notifier).switchShopType(type);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
          border: Border.all(color: isSelected ? AppColors.primary : Colors.black.withOpacity(0.05), width: 2),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 10)] : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary, size: 24),
            const SizedBox(height: 12),
            Text(
              title, 
              style: GoogleFonts.outfit(
                fontSize: 13, 
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softShadow,
          border: Border.all(color: Colors.black.withOpacity(0.02)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 20),
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(value, style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}

class _QuickActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 140,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softShadow,
          border: Border.all(color: Colors.black.withOpacity(0.02)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
