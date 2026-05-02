import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shop_managment_system/features/billing/domain/entities/bill.dart';
import 'package:shop_managment_system/features/billing/presentation/providers/billing_provider.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/core/widgets/reusable_widgets.dart';

class ServiceDetailsForm extends ConsumerStatefulWidget {
  const ServiceDetailsForm({super.key});

  @override
  ConsumerState<ServiceDetailsForm> createState() => _ServiceDetailsFormState();
}

class _ServiceDetailsFormState extends ConsumerState<ServiceDetailsForm> {
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _serialCtrl = TextEditingController();
  final _problemTitleCtrl = TextEditingController();
  final _problemDescCtrl = TextEditingController();
  final _advanceCtrl = TextEditingController();
  final _estimateCtrl = TextEditingController();
  
  DateTime? _expectedDate;
  String _priority = 'Medium';
  String _status = 'Received';
  Map<String, bool> _checklist = {
    'Power On': true,
    'Display': true,
    'Keyboard': true,
    'Touchpad': true,
    'Wi-Fi/BT': true,
    'Speakers': true,
    'USB Ports': true,
    'Webcam': true,
    'Battery': true,
    'Charger': true,
    'Mic': true,
    'Body/Scratches': false,
    'Hinges': true,
    'Liquid Damage': false,
    'OS Boot': true,
  };

  @override
  void initState() {
    super.initState();
    final current = ref.read(billingProvider).currentServiceData;
    if (current != null) {
      _brandCtrl.text = current.brand;
      _modelCtrl.text = current.model;
      _serialCtrl.text = current.serialNumber;
      _problemTitleCtrl.text = current.problemTitle;
      _problemDescCtrl.text = current.problemDescription;
      _advanceCtrl.text = current.advanceAmount.toString();
      _estimateCtrl.text = current.estimateAmount.toString();
      _expectedDate = current.expectedDate;
      _priority = current.priority;
      _status = current.status;
      _checklist = Map<String, bool>.from(current.checklist);
    }
  }

  void _update() {
    ref.read(billingProvider.notifier).updateServiceData(ServiceData(
      brand: _brandCtrl.text,
      model: _modelCtrl.text,
      serialNumber: _serialCtrl.text,
      problemTitle: _problemTitleCtrl.text,
      problemDescription: _problemDescCtrl.text,
      advanceAmount: double.tryParse(_advanceCtrl.text) ?? 0.0,
      estimateAmount: double.tryParse(_estimateCtrl.text) ?? 0.0,
      expectedDate: _expectedDate,
      priority: _priority,
      status: _status,
      checklist: _checklist,
      technicianName: 'Rajiv', // Mocked as seen in image
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── FORM HEADER ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            color: AppColors.primary.withOpacity(0.05),
            child: Row(
              children: [
                Icon(Icons.handyman_rounded, color: AppColors.primary, size: 22),
                const SizedBox(width: 12),
                Text('SERVICE JOB CARD DATA', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 1.2, color: AppColors.primary)),
                const Spacer(),
                _statusChip(_status),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── SECTION 1: DEVICE IDENTITY ───────────────────────
                _formSectionHeader('DEVICE SPECIFICATIONS', Icons.devices_other_rounded),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: AppTextField(label: 'BRAND / MAKE', controller: _brandCtrl, hint: 'e.g. Apple', onChanged: (_) => _update())),
                    const SizedBox(width: 16),
                    Expanded(child: AppTextField(label: 'MODEL NAME / NO', controller: _modelCtrl, hint: 'e.g. A2681', onChanged: (_) => _update())),
                    const SizedBox(width: 16),
                    Expanded(child: AppTextField(label: 'SERIAL NUMBER (S/N)', controller: _serialCtrl, hint: 'FDGP...', onChanged: (_) => _update())),
                  ],
                ),
                
                const SizedBox(height: 40),

                // ─── SECTION 2: PROBLEM DIAGNOSTICS ──────────────────
                _formSectionHeader('PROBLEM DIAGNOSTICS', Icons.troubleshoot_rounded),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          AppTextField(label: 'ISSUE TITLE', controller: _problemTitleCtrl, hint: 'e.g. NO POWER / DISPLAY FLICKER', onChanged: (_) => _update()),
                          const SizedBox(height: 16),
                          AppTextField(label: 'DETAILED DESCRIPTION', controller: _problemDescCtrl, hint: 'Describe signs of failure...', maxLines: 3, onChanged: (_) => _update()),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          _buildDropdown('PRIORITY LEVEL', _priority, ['Low', 'Medium', 'High'], (v) {
                            setState(() => _priority = v!);
                            _update();
                          }),
                          const SizedBox(height: 16),
                          _buildDatePicker(),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // ─── SECTION 3: PRE-REPAIR CHECKLIST ──────────────────
                _formSectionHeader('PRE-REPAIR CONDITION CHECKLIST', Icons.fact_check_rounded),
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 44,
                  ),
                  itemCount: _checklist.length,
                  itemBuilder: (context, index) {
                    final key = _checklist.keys.elementAt(index);
                    final value = _checklist[key]!;
                    return InkWell(
                      onTap: () {
                        setState(() => _checklist[key] = !value);
                        _update();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: value ? AppColors.success.withOpacity(0.08) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: value ? AppColors.success.withOpacity(0.3) : Colors.black.withOpacity(0.08)),
                        ),
                        child: Row(
                          children: [
                            Icon(value ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 14, color: value ? AppColors.success : Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(child: Text(key, style: TextStyle(fontSize: 11, fontWeight: value ? FontWeight.bold : FontWeight.normal, color: value ? AppColors.success : AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 48),

                // ─── SECTION 4: FINANCIALS ────────────────────────────
                _formSectionHeader('SERVICE QUOTATION & PAYMENTS', Icons.account_balance_wallet_rounded),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: AppTextField(label: 'ESTIMATED SERVICE COST (₹)', controller: _estimateCtrl, hint: '0.00', keyboardType: TextInputType.number, onChanged: (_) => _update())),
                    const SizedBox(width: 16),
                    Expanded(child: AppTextField(label: 'ADVANCE PAYMENT RECEIVED (₹)', controller: _advanceCtrl, hint: '0.00', keyboardType: TextInputType.number, onChanged: (_) => _update(), prefixIcon: Icons.payments_rounded)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDropdown('CURRENT SERVICE STATUS', _status, ['Received', 'In-Progress', 'Ready', 'Delivered'], (v) {
                        setState(() => _status = v!);
                        _update();
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _formSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: AppColors.textMuted)),
        const SizedBox(width: 16),
        Expanded(child: Divider(color: Colors.black.withOpacity(0.05))),
      ],
    );
  }

  Widget _statusChip(String status) {
    Color color = AppColors.primary;
    if (status == 'In-Progress') color = Colors.orange;
    if (status == 'Ready') color = AppColors.success;
    if (status == 'Delivered') color = Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _expectedDate ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (date != null) {
          setState(() => _expectedDate = date);
          _update();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.black.withOpacity(0.03))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('EXPECTED DATE', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_month_rounded, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(_expectedDate != null ? DateFormat('dd MMM yyyy').format(_expectedDate!) : 'Set Promise Date', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
          DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)))).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
