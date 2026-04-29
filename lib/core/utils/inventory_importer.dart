import 'dart:convert';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shop_managment_system/features/inventory/domain/entities/product.dart';
import 'package:uuid/uuid.dart';

class InventoryImporter {
  static const _uuid = Uuid();

  /// Picks a file and parses it into a list of Products
  static Future<List<Product>> pickAndParse() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'csv'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return [];

    final file = result.files.first;
    
    if (file.extension == 'xlsx') {
      return _parseExcel(file.bytes!);
    } else if (file.extension == 'csv') {
      return _parseCsv(file.bytes!);
    }
    
    return [];
  }

  static List<Product> _parseExcel(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);
    final List<Product> products = [];

    for (var table in excel.tables.keys) {
      final rows = excel.tables[table]?.rows;
      if (rows == null || rows.length < 2) continue; // Skip header

      // Assume order: Name, Category, Purchase Price, Selling Price, Stock, Barcode
      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];
        if (row.isEmpty) continue;

        try {
          products.add(Product(
            id: _uuid.v4(),
            name: row[0]?.value?.toString() ?? 'Unnamed Product',
            category: row[1]?.value?.toString() ?? 'General',
            purchasePrice: double.tryParse(row[2]?.value?.toString() ?? '0') ?? 0.0,
            sellingPrice: double.tryParse(row[3]?.value?.toString() ?? '0') ?? 0.0,
            stockQuantity: int.tryParse(row[4]?.value?.toString() ?? '0') ?? 0,
            barcode: row[5]?.value?.toString() ?? '',
          ));
        } catch (_) {
          // Skip malformed rows
        }
      }
    }
    return products;
  }

  static List<Product> _parseCsv(List<int> bytes) {
    final content = utf8.decode(bytes);
    final lines = content.split('\n');
    final List<Product> products = [];

    if (lines.length < 2) return [];

    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final parts = line.split(',');
      if (parts.length < 5) continue;

      try {
        products.add(Product(
          id: _uuid.v4(),
          name: parts[0].trim(),
          category: parts[1].trim(),
          purchasePrice: double.tryParse(parts[2].trim()) ?? 0.0,
          sellingPrice: double.tryParse(parts[3].trim()) ?? 0.0,
          stockQuantity: int.tryParse(parts[4].trim()) ?? 0,
          barcode: parts.length > 5 ? parts[5].trim() : '',
        ));
      } catch (_) {}
    }
    return products;
  }
}
