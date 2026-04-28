import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import '../../core/constants/app_constants.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final featureAccess = ref.watch(featureAccessProvider);
    final authNotifier = ref.read(authProvider.notifier);

    if (!authState.isAuthenticated || authState.user == null) {
      return const LoginScreen();
    }

    final user = authState.user!;
    final availableFeatures = authNotifier.availableFeatures;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          // License status indicator
          _buildLicenseStatusIndicator(user),
          const SizedBox(width: 16),
          // User menu
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                user.email.isNotEmpty ? user.email[0].toUpperCase() : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onSelected: (value) {
              if (value == 'sign_out') {
                authNotifier.signOut();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person_outline),
                    const SizedBox(width: 8),
                    Text(
                      'Profile',
                      style: GoogleFonts.poppins(),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    const Icon(Icons.settings_outlined),
                    const SizedBox(width: 8),
                    Text(
                      'Settings',
                      style: GoogleFonts.poppins(),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'sign_out',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      'Sign Out',
                      style: GoogleFonts.poppins(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            _buildWelcomeSection(user),
            const SizedBox(height: 24),

            // License Information Card
            _buildLicenseCard(user),
            const SizedBox(height: 24),

            // Features Grid
            _buildFeaturesGrid(availableFeatures),
            const SizedBox(height: 24),

            // Quick Stats (if available)
            if (availableFeatures.contains(AppConstants.featureDashboard))
              _buildQuickStats(),
            const SizedBox(height: 24),

            // Recent Activity (placeholder)
            if (availableFeatures.contains(AppConstants.featureReports))
              _buildRecentActivity(),
          ],
        ),
      ),
    );
  }

  Widget _buildLicenseStatusIndicator(user) {
    final isExpiringSoon = user.isLicenseExpiringSoon;
    final isExpired = user.isLicenseExpired;
    
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (isExpired) {
      statusColor = Colors.red;
      statusText = 'Expired';
      statusIcon = Icons.error;
    } else if (isExpiringSoon) {
      statusColor = Colors.orange;
      statusText = 'Expiring Soon';
      statusIcon = Icons.warning;
    } else {
      statusColor = Colors.green;
      statusText = 'Active';
      statusIcon = Icons.check_circle;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, size: 16, color: statusColor),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(user) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back!',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              user.email,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Shop Management System v${AppConstants.appVersion}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLicenseCard(user) {
    final daysUntilExpiry = user.daysUntilExpiry;
    final isExpired = user.isLicenseExpired;
    final isExpiringSoon = user.isLicenseExpiringSoon;

    Color cardColor;
    Color textColor;
    String statusMessage;

    if (isExpired) {
      cardColor = Colors.red[50]!;
      textColor = Colors.red[700]!;
      statusMessage = 'Your license has expired. Please renew to continue using the application.';
    } else if (isExpiringSoon) {
      cardColor = Colors.orange[50]!;
      textColor = Colors.orange[700]!;
      statusMessage = 'Your license expires in $daysUntilExpiry days. Please renew soon to avoid interruption.';
    } else {
      cardColor = Colors.green[50]!;
      textColor = Colors.green[700]!;
      statusMessage = 'Your license is active and valid.';
    }

    return Card(
      color: cardColor,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isExpired ? Icons.error : isExpiringSoon ? Icons.warning : Icons.check_circle,
                  color: textColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'License Information',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              statusMessage,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildLicenseInfoItem(
                    'Expiry Date',
                    _formatDate(user.licenseExpiry),
                    textColor,
                  ),
                ),
                Expanded(
                  child: _buildLicenseInfoItem(
                    'Days Remaining',
                    isExpired ? '0' : '$daysUntilExpiry',
                    textColor,
                  ),
                ),
                Expanded(
                  child: _buildLicenseInfoItem(
                    'Features',
                    '${user.features.length}',
                    textColor,
                  ),
                ),
              ],
            ),
            if (isExpired || isExpiringSoon)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ElevatedButton(
                  onPressed: _handleRenewLicense,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: textColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    'Renew License',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLicenseInfoItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: color.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesGrid(List<String> features) {
    final featureItems = _getAvailableFeatureItems(features);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Features',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
          ),
          itemCount: featureItems.length,
          itemBuilder: (context, index) {
            final feature = featureItems[index];
            return _buildFeatureCard(feature);
          },
        ),
      ],
    );
  }

  Widget _buildFeatureCard(FeatureItem feature) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: feature.isEnabled ? () => _handleFeatureTap(feature) : null,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                feature.icon,
                size: 40,
                color: feature.isEnabled
                    ? Theme.of(context).primaryColor
                    : Colors.grey[400],
              ),
              const SizedBox(height: 8),
              Text(
                feature.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: feature.isEnabled ? Colors.grey[800] : Colors.grey[500],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                feature.description,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: feature.isEnabled ? Colors.grey[600] : Colors.grey[400],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Stats',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatCard('Total Sales', '\$12,345', Icons.trending_up)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard('Orders', '156', Icons.shopping_cart)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard('Customers', '89', Icons.people)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: Column(
            children: [
              _buildActivityItem('New order #1234', '2 minutes ago', Icons.shopping_bag),
              _buildActivityItem('Payment received', '1 hour ago', Icons.payment),
              _buildActivityItem('Customer registered', '3 hours ago', Icons.person_add),
              _buildActivityItem('Inventory updated', '5 hours ago', Icons.inventory),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(String title, String time, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title, style: GoogleFonts.poppins()),
      subtitle: Text(time, style: GoogleFonts.poppins(fontSize: 12)),
    );
  }

  List<FeatureItem> _getAvailableFeatureItems(List<String> features) {
    final allFeatures = {
      AppConstants.featureDashboard: FeatureItem(
        key: AppConstants.featureDashboard,
        title: 'Dashboard',
        description: 'Overview and analytics',
        icon: Icons.dashboard,
        isEnabled: features.contains(AppConstants.featureDashboard),
      ),
      AppConstants.featureInventory: FeatureItem(
        key: AppConstants.featureInventory,
        title: 'Inventory',
        description: 'Manage products',
        icon: Icons.inventory,
        isEnabled: features.contains(AppConstants.featureInventory),
      ),
      AppConstants.featureSales: FeatureItem(
        key: AppConstants.featureSales,
        title: 'Sales',
        description: 'Process sales',
        icon: Icons.point_of_sale,
        isEnabled: features.contains(AppConstants.featureSales),
      ),
      AppConstants.featureReports: FeatureItem(
        key: AppConstants.featureReports,
        title: 'Reports',
        description: 'View reports',
        icon: Icons.bar_chart,
        isEnabled: features.contains(AppConstants.featureReports),
      ),
      AppConstants.featureCustomers: FeatureItem(
        key: AppConstants.featureCustomers,
        title: 'Customers',
        description: 'Customer management',
        icon: Icons.people,
        isEnabled: features.contains(AppConstants.featureCustomers),
      ),
      AppConstants.featureSuppliers: FeatureItem(
        key: AppConstants.featureSuppliers,
        title: 'Suppliers',
        description: 'Supplier management',
        icon: Icons.local_shipping,
        isEnabled: features.contains(AppConstants.featureSuppliers),
      ),
      AppConstants.featureSettings: FeatureItem(
        key: AppConstants.featureSettings,
        title: 'Settings',
        description: 'App settings',
        icon: Icons.settings,
        isEnabled: features.contains(AppConstants.featureSettings),
      ),
    };

    return allFeatures.values.toList();
  }

  void _handleFeatureTap(FeatureItem feature) {
    if (!feature.isEnabled) return;

    // TODO: Navigate to feature screens
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening ${feature.title}...'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _handleRenewLicense() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Renew License',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Please contact our sales team to renew your license.\n\nEmail: sales@shopmanager.com\nPhone: +1-800-SHOP-RENEW',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class FeatureItem {
  final String key;
  final String title;
  final String description;
  final IconData icon;
  final bool isEnabled;

  FeatureItem({
    required this.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.isEnabled,
  });
}
