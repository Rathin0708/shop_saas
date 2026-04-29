import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';

class HardwareHubScreen extends StatefulWidget {
  const HardwareHubScreen({super.key});

  @override
  State<HardwareHubScreen> createState() => _HardwareHubScreenState();
}

class _HardwareHubScreenState extends State<HardwareHubScreen> {
  bool _printerConnected = false;
  bool _scannerActive = true;
  String _selectedPrinter = 'None';
  final List<String> _availablePrinters = ['XP-80C (USB)', 'Bluetooth Printer Gen2', 'Network Printer 192.168.1.50'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Hardware & Peripheral Hub', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(),
            const SizedBox(height: 32),
            
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildHardwareCategory(
                  title: 'Thermal Printers',
                  icon: Icons.print_rounded,
                  description: 'Configure receipts and label printing settings.',
                  child: Column(
                    children: [
                      _buildToggleRow('Auto-print after checkout', true),
                      const SizedBox(height: 16),
                      _buildDropdownRow('Selected Printer', _selectedPrinter, _availablePrinters, (v) => setState(() => _selectedPrinter = v!)),
                      const SizedBox(height: 24),
                      _buildActionBtn('Print Test Page', Icons.receipt_long_rounded, () {}),
                    ],
                  ),
                )),
                const SizedBox(width: 24),
                Expanded(child: _buildHardwareCategory(
                  title: 'Barcode Scanners',
                  icon: Icons.barcode_reader,
                  description: 'Manage USB and Wireless scanning devices.',
                  child: Column(
                    children: [
                      _buildToggleRow('Enable Continuous Scanning', _scannerActive),
                      const SizedBox(height: 16),
                      _buildToggleRow('Beep on successful scan', true),
                      const SizedBox(height: 24),
                      _buildActionBtn('Recalibrate Scanner', Icons.refresh_rounded, () {}),
                    ],
                  ),
                )),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildHardwareCategory(
                  title: 'Cash Drawers',
                  icon: Icons.money_rounded,
                  description: 'Automatic drawer trigger via printer RJ11.',
                  child: _buildToggleRow('Open drawer on cash payments', true),
                )),
                const SizedBox(width: 24),
                Expanded(child: _buildHardwareCategory(
                  title: 'Secondary Display',
                  icon: Icons.monitor_rounded,
                  description: 'Show total amount to customers on 2nd screen.',
                  child: _buildActionBtn('Detect Displays', Icons.search_rounded, () {}),
                )),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          _StatusIndicator(label: 'Printer', isActive: _printerConnected, icon: Icons.print),
          const SizedBox(width: 32),
          _StatusIndicator(label: 'Scanner', isActive: _scannerActive, icon: Icons.barcode_reader),
          const SizedBox(width: 32),
          _StatusIndicator(label: 'Cloud Sync', isActive: true, icon: Icons.cloud_done),
        ],
      ),
    );
  }

  Widget _buildHardwareCategory({required String title, required IconData icon, required String description, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: AppColors.softShadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }

  Widget _buildToggleRow(String label, bool value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        Switch.adaptive(value: value, onChanged: (v) {}, activeColor: AppColors.primary),
      ],
    );
  }

  Widget _buildDropdownRow(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value == 'None' ? null : value,
          hint: const Text('Select Device'),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildActionBtn(String label, IconData icon, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final String label;
  final bool isActive;
  final IconData icon;

  const _StatusIndicator({required this.label, required this.isActive, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: isActive ? AppColors.success : Colors.grey[300], size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            Text(isActive ? 'CONNECTED' : 'DISCONNECTED', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: isActive ? AppColors.success : Colors.grey)),
          ],
        ),
      ],
    );
  }
}
