import 'package:flutter/material.dart';
import 'package:shop_managment_system/features/billing/domain/entities/billing_config.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';

class DynamicFieldWidget extends StatelessWidget {
  final BillingField field;
  final dynamic value;
  final Function(dynamic) onChanged;

  const DynamicFieldWidget({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (field.type == 'dropdown' && field.options != null) {
      return DropdownButtonFormField<String>(
        value: value as String?,
        decoration: InputDecoration(labelText: _capitalize(field.name)),
        items: field.options!.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
        onChanged: onChanged,
      );
    }

    if (field.type == 'textarea') {
      return TextFormField(
        initialValue: value?.toString(),
        decoration: InputDecoration(labelText: _capitalize(field.name)),
        maxLines: 3,
        onChanged: onChanged,
      );
    }

    if (field.type == 'barcode') {
      return TextFormField(
        initialValue: value?.toString(),
        decoration: InputDecoration(
          labelText: _capitalize(field.name),
          suffixIcon: const Icon(Icons.qr_code_scanner),
        ),
        onChanged: onChanged,
      );
    }

    return TextFormField(
      initialValue: value?.toString(),
      decoration: InputDecoration(labelText: _capitalize(field.name)),
      keyboardType: field.type == 'number' ? TextInputType.number : TextInputType.text,
      onChanged: (val) {
        if (field.type == 'number') {
          onChanged(double.tryParse(val) ?? 0.0);
        } else {
          onChanged(val);
        }
      },
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class BillSummaryWidget extends StatelessWidget {
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final Map<String, double> extraCharges;
  final String currency;

  const BillSummaryWidget({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.extraCharges,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SummaryRow(label: 'Subtotal', value: subtotal, currency: currency),
        if (discount > 0)
          _SummaryRow(label: 'Discount', value: -discount, currency: currency, color: Colors.red),
        ...extraCharges.entries.where((e) => e.value > 0).map((e) => 
          _SummaryRow(label: e.key, value: e.value, currency: currency)
        ),
        if (tax > 0)
          _SummaryRow(label: 'Tax (GST)', value: tax, currency: currency),
        const Divider(thickness: 2),
        _SummaryRow(label: 'TOTAL', value: total, currency: currency, isBold: true, fontSize: 24),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final String currency;
  final bool isBold;
  final double fontSize;
  final Color? color;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.currency,
    this.isBold = false,
    this.fontSize = 16,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: fontSize, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            '$currency${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: fontSize, 
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? (isBold ? AppColors.primary : AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentSection extends StatelessWidget {
  final Function(String) onPaymentMethodSelected;
  final String selectedMethod;

  const PaymentSection({
    super.key,
    required this.onPaymentMethodSelected,
    required this.selectedMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: ['Cash', 'UPI', 'Card', 'Credit'].map((method) => 
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(method),
                selected: selectedMethod == method,
                onSelected: (selected) => selected ? onPaymentMethodSelected(method) : null,
              ),
            )
          ).toList(),
        ),
      ],
    );
  }
}
