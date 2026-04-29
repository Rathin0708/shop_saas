import 'package:flutter/material.dart';
import 'package:shop_managment_system/features/billing/domain/entities/billing_config.dart';
import 'package:shop_managment_system/core/theme/app_theme.dart';
import 'package:shop_managment_system/features/billing/domain/entities/bill.dart';

/// Renders individual form fields dynamically based on configuration
class DynamicFieldRenderer extends StatelessWidget {
  final BillingField field;
  final dynamic value;
  final Function(dynamic) onChanged;

  const DynamicFieldRenderer({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    switch (field.type) {
      case 'dropdown':
        return DropdownButtonFormField<String>(
          value: value as String?,
          decoration: InputDecoration(labelText: _capitalize(field.name), contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
          items: field.options?.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList() ?? [],
          onChanged: onChanged,
        );
      case 'textarea':
        return TextFormField(
          initialValue: value?.toString(),
          decoration: InputDecoration(labelText: _capitalize(field.name)),
          maxLines: 3,
          onChanged: onChanged,
        );
      case 'barcode':
        return TextFormField(
          initialValue: value?.toString(),
          decoration: InputDecoration(
            labelText: _capitalize(field.name),
            suffixIcon: const Icon(Icons.qr_code_scanner, size: 20),
          ),
          onChanged: onChanged,
        );
      case 'number':
        return TextFormField(
          initialValue: value?.toString(),
          decoration: InputDecoration(labelText: _capitalize(field.name)),
          keyboardType: TextInputType.number,
          onChanged: (val) => onChanged(double.tryParse(val) ?? 0.0),
        );
      default:
        return TextFormField(
          initialValue: value?.toString(),
          decoration: InputDecoration(labelText: _capitalize(field.name)),
          onChanged: onChanged,
        );
    }
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// A reusable row for the billing items cart
class BillingItemRow extends StatelessWidget {
  final BillItem item;
  final BillingConfig config;
  final VoidCallback onRemove;
  final Function(int) onQuantityChanged;
  final Function(String, dynamic) onDataChanged;

  const BillingItemRow({
    super.key,
    required this.item,
    required this.config,
    required this.onRemove,
    required this.onQuantityChanged,
    required this.onDataChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.black12), borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('Price: ${item.price}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),
                _QuantitySelector(
                  quantity: item.quantity,
                  onChanged: onQuantityChanged,
                ),
                const SizedBox(width: 16),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20), onPressed: onRemove),
              ],
            ),
            if (config.fields.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: config.fields.map((field) => SizedBox(
                  width: 130,
                  child: DynamicFieldRenderer(
                    field: field,
                    value: item.dynamicData[field.name],
                    onChanged: (val) => onDataChanged(field.name, val),
                  ),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final Function(int) onChanged;

  const _QuantitySelector({required this.quantity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.black12), borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 16), 
            onPressed: () => onChanged(quantity - 1),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 16), 
            onPressed: () => onChanged(quantity + 1),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}
