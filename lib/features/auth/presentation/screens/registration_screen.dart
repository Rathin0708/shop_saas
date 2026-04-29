import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ownerNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _shopNameCtrl = TextEditingController();
  final _shopTypeCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  
  bool _isLoading = false;

  @override
  void dispose() {
    _ownerNameCtrl.dispose();
    _emailCtrl.dispose();
    _shopNameCtrl.dispose();
    _shopTypeCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      // Simulate API call for registration
      await Future.delayed(const Duration(seconds: 2));
      setState(() => _isLoading = false);
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Registration Successful!'),
            content: const Text('Your Shop ID has been sent to your email. You can now use it to activate your store.'),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // close dialog
                  Navigator.pop(context); // go back to login
                },
                child: const Text('Back to Activation'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // Left Side - Info Card
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(64),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, Color(0xFF4F46E5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.rocket_launch_rounded, size: 80, color: Colors.white),
                  const SizedBox(height: 32),
                  Text(
                    'Scale Your Business\nto the Next Level.',
                    style: GoogleFonts.outfit(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _FeatureItem(icon: Icons.check_circle_outline, text: 'Inventory Management'),
                  _FeatureItem(icon: Icons.check_circle_outline, text: 'Advanced Billing & GST'),
                  _FeatureItem(icon: Icons.check_circle_outline, text: 'Staff Performance Tracking'),
                  _FeatureItem(icon: Icons.check_circle_outline, text: 'Real-time Analytics Dashboard'),
                ],
              ),
            ),
          ),
          // Right Side - Form
          Expanded(
            flex: 6,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 64),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(height: 16),
                        Text('Create Your Account', style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Start your 14-day free trial today.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                        const SizedBox(height: 48),
                        
                        _FormSectionTitle(title: 'Owner Information'),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: AppTextField(label: 'Full Name', controller: _ownerNameCtrl, hint: 'e.g. John Doe', validator: (v) => v!.isEmpty ? 'Required' : null)),
                            const SizedBox(width: 16),
                            Expanded(child: AppTextField(label: 'Email', controller: _emailCtrl, hint: 'owner@shop.com', validator: (v) => v!.contains('@') ? null : 'Invalid Email')),
                          ],
                        ),
                        const SizedBox(height: 24),
                        
                        _FormSectionTitle(title: 'Business Details'),
                        const SizedBox(height: 16),
                        AppTextField(label: 'Shop Name', controller: _shopNameCtrl, hint: 'e.g. Supermart X', validator: (v) => v!.isEmpty ? 'Required' : null),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: AppTextField(label: 'Shop Type', controller: _shopTypeCtrl, hint: 'e.g. Supermarket')),
                            const SizedBox(width: 16),
                            Expanded(child: AppTextField(label: 'Phone', controller: _phoneCtrl, hint: 'e.g. 9876543210', validator: (v) => v!.isEmpty ? 'Required' : null)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppTextField(label: 'Address', controller: _addressCtrl, hint: 'e.g. 123, Park Lane, New York'),
                        
                        const SizedBox(height: 48),
                        PrimaryButton(
                          text: 'Get Started Now', 
                          onPressed: _handleRegister,
                          isLoading: _isLoading,
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: Wrap(
                            children: [
                              const Text('By signing up, you agree to our '),
                              Text('Terms', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                              const Text(' and '),
                              Text('Privacy Policy', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ],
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

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  final String title;
  const _FormSectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 1),
    );
  }
}
