import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/features/settings/presentation/providers/settings_provider.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _currencyController;
  late TextEditingController _taxController;
  late TextEditingController _addressController;
  late TextEditingController _contactController;
  late TextEditingController _headerController;
  late TextEditingController _footerController;
  late TextEditingController _upiController;
  bool _showSavings = true;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _nameController = TextEditingController(text: s.shopName);
    _currencyController = TextEditingController(text: s.currencySymbol);
    _taxController = TextEditingController(text: s.taxPercentage.toString());
    _addressController = TextEditingController(text: s.address);
    _contactController = TextEditingController(text: s.contact);
    _headerController = TextEditingController(text: s.receiptHeader);
    _footerController = TextEditingController(text: s.receiptFooter);
    _upiController = TextEditingController(text: s.upiId);
    _showSavings = s.showSavingsOnReceipt;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    _taxController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    _headerController.dispose();
    _footerController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final newSettings = ShopSettings(
      shopName: _nameController.text,
      currencySymbol: _currencyController.text,
      taxPercentage: double.tryParse(_taxController.text) ?? 0.0,
      address: _addressController.text,
      contact: _contactController.text,
      receiptHeader: _headerController.text,
      receiptFooter: _footerController.text,
      upiId: _upiController.text.isEmpty ? null : _upiController.text,
      showSavingsOnReceipt: _showSavings,
    );
    ref.read(settingsProvider.notifier).updateSettings(newSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuration saved successfully!'), 
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Store Configuration', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // General Business Info
                    Expanded(
                      flex: 1,
                      child: _buildSettingsCard(
                        title: 'Business Identity',
                        icon: Icons.business_rounded,
                        children: [
                          AppTextField(label: 'STORE DISPLAY NAME', controller: _nameController, hint: 'e.g. Supermart X'),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: AppTextField(label: 'CURRENCY', controller: _currencyController, hint: '₹')),
                              const SizedBox(width: 16),
                              Expanded(child: AppTextField(label: 'TAX (%)', controller: _taxController, keyboardType: TextInputType.number)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AppTextField(label: 'CONTACT NUMBER', controller: _contactController, hint: '+91 ...'),
                          const SizedBox(height: 16),
                          AppTextField(label: 'FULL ADDRESS', controller: _addressController, hint: 'Street, City, State'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 32),
                    // Receipt Customization
                    Expanded(
                      flex: 1,
                      child: _buildSettingsCard(
                        title: 'Receipt Branding',
                        icon: Icons.receipt_long_rounded,
                        children: [
                          AppTextField(label: 'RECEIPT HEADER', controller: _headerController, hint: 'e.g. Welcome to our Shop'),
                          const SizedBox(height: 16),
                          AppTextField(label: 'RECEIPT FOOTER', controller: _footerController, hint: 'e.g. Come back soon!'),
                          const SizedBox(height: 16),
                          AppTextField(label: 'UPI ID FOR QR PAYMENTS', controller: _upiController, hint: 'yourname@upi', prefixIcon: Icons.qr_code_2_rounded),
                          const SizedBox(height: 24),
                          SwitchListTile(
                            title: const Text('Show Total Savings', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            subtitle: const Text('Prints "You Saved ₹X" on the receipt', style: TextStyle(fontSize: 12)),
                            value: _showSavings,
                            activeColor: AppColors.primary,
                            onChanged: (v) => setState(() => _showSavings = v),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: 300,
                  child: PrimaryButton(
                    text: 'APPLY CONFIGURATION',
                    icon: Icons.verified_user_rounded,
                    onPressed: _saveSettings,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(width: 16),
              Text(title.toUpperCase(), style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 32),
          ...children,
        ],
      ),
    );
  }
}
