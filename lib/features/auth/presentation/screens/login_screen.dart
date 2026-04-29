import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/features/license/presentation/providers/license_provider.dart';
import 'package:shop_managment_system/features/auth/presentation/screens/registration_screen.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';

class ShopLoginScreen extends ConsumerStatefulWidget {
  const ShopLoginScreen({super.key});

  @override
  ConsumerState<ShopLoginScreen> createState() => _ShopLoginScreenState();
}

class _ShopLoginScreenState extends ConsumerState<ShopLoginScreen> {
  final _emailController = TextEditingController();
  final _shopIdController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _shopIdController.dispose();
    super.dispose();
  }

  void _handleActivation() async {
    if (_formKey.currentState!.validate()) {
      final success = await ref.read(licenseControllerProvider.notifier).validateAndActivate(
            _shopIdController.text.trim(),
            _emailController.text.trim(),
          );
      
      if (!success && mounted) {
        final error = ref.read(licenseControllerProvider).errorMessage;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? 'Activation Failed'), 
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final licenseState = ref.watch(licenseControllerProvider);

    return Scaffold(
      body: Row(
        children: [
          // Left Side - Branding (Updated with Gradient)
          Expanded(
            flex: 4,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, Color(0xFF4F46E5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.storefront_rounded, size: 100, color: Colors.white),
                    const SizedBox(height: 32),
                    Text(
                      'ShopOS SaaS',
                      style: GoogleFonts.outfit(fontSize: 48, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Professional Retail Management',
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                    ),
                    const SizedBox(height: 48),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: const Text('WINDOWS DESKTOP EDITION', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Right Side - Activation Form
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 120),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Activate Store',
                          style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        const Text('Enter your credentials to sync with the cloud.'),
                        const SizedBox(height: 48),
                        AppTextField(
                          label: 'SHOP ID',
                          hint: 'e.g. SHOP-12345',
                          controller: _shopIdController,
                          prefixIcon: Icons.vpn_key_rounded,
                          validator: (value) => value == null || value.isEmpty ? 'Shop ID is required' : null,
                        ),
                        const SizedBox(height: 24),
                        AppTextField(
                          label: 'EMAIL ADDRESS',
                          hint: 'owner@shop.com',
                          controller: _emailController,
                          prefixIcon: Icons.alternate_email_rounded,
                          validator: (value) => value == null || !value.contains('@') ? 'Enter a valid email' : null,
                        ),
                        const SizedBox(height: 40),
                        PrimaryButton(
                          text: 'ACTIVATE STORE',
                          onPressed: _handleActivation,
                          isLoading: licenseState.status == LicenseStatus.checking,
                          icon: Icons.bolt_rounded,
                        ),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text('OR', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.bold)),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const RegistrationScreen())),
                            icon: const Icon(Icons.add_business_rounded),
                            label: const Text('CREATE NEW SHOP ACCOUNT'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              side: BorderSide(color: AppColors.primary.withOpacity(0.5)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
