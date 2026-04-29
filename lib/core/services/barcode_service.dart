import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:barcode/barcode.dart';
import 'package:shop_managment_system/features/inventory/domain/entities/product.dart';

class BarcodeService {
  /// Generates a PDF with barcode labels and sends to printer
  static Future<void> printLabel(Product product, {int count = 1}) async {
    final doc = pw.Document();
    
    // Typical label size (e.g., 50mm x 25mm)
    final PdfPageFormat format = PdfPageFormat(50 * PdfPageFormat.mm, 25 * PdfPageFormat.mm);

    doc.addPage(
      pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(2 * PdfPageFormat.mm),
        build: (pw.Context context) {
          return pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                product.name.toUpperCase(),
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                maxLines: 1,
                overflow: pw.TextOverflow.clip,
              ),
              pw.SizedBox(height: 2),
              pw.Container(
                height: 12 * PdfPageFormat.mm,
                child: pw.BarcodeWidget(
                  barcode: Barcode.code128(),
                  data: product.barcode ?? product.id,
                  drawText: true,
                  textStyle: pw.TextStyle(fontSize: 7),
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                'Price: ${product.sellingPrice}',
                style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Label_${product.name}',
    );
  }

  /// Generates a random unique barcode
  static String generateBarcode() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.millisecond.toString().padLeft(3, '0')}';
  }
}
