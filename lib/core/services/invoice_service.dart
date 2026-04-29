import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shop_managment_system/features/billing/domain/entities/bill.dart';
import 'package:shop_managment_system/features/settings/presentation/providers/settings_provider.dart';

enum InvoiceFormat { roll80, a4 }

class InvoiceService {
  static Future<void> generateAndPrint(Bill bill, ShopSettings settings, {InvoiceFormat format = InvoiceFormat.roll80}) async {
    final pdf = await _generatePdf(bill, settings, format: format);
    await Printing.layoutPdf(onLayout: (PdfPageFormat _) async => pdf.save());
  }

  static Future<void> generateAndShare(Bill bill, ShopSettings settings, {InvoiceFormat format = InvoiceFormat.roll80}) async {
    final pdf = await _generatePdf(bill, settings, format: format);
    await Printing.sharePdf(bytes: await pdf.save(), filename: 'invoice_${bill.id}.pdf');
  }

  static Future<pw.Document> _generatePdf(Bill bill, ShopSettings settings, {InvoiceFormat format = InvoiceFormat.roll80}) async {
    final pdf = pw.Document();

    if (format == InvoiceFormat.roll80) {
      _addRoll80Page(pdf, bill, settings);
    } else {
      _addA4Page(pdf, bill, settings);
    }

    return pdf;
  }

  static void _addRoll80Page(pw.Document pdf, Bill bill, ShopSettings settings) {
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(child: pw.Text(settings.shopName, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold))),
              pw.Center(child: pw.Text(settings.receiptHeader, style: const pw.TextStyle(fontSize: 7))),
              if (settings.address.isNotEmpty) pw.Center(child: pw.Text(settings.address, style: const pw.TextStyle(fontSize: 7), textAlign: pw.TextAlign.center)),
              if (settings.contact.isNotEmpty) pw.Center(child: pw.Text('Ph: ${settings.contact}', style: const pw.TextStyle(fontSize: 7))),
              
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Bill: ${bill.id}', style: const pw.TextStyle(fontSize: 6)),
                  pw.Text('Date: ${bill.createdAt.toString().substring(0, 16)}', style: const pw.TextStyle(fontSize: 6)),
                ],
              ),
              if (bill.customerName != null && bill.customerName!.isNotEmpty) 
                pw.Text('Customer: ${bill.customerName} (${bill.customerPhone ?? ""})', style: const pw.TextStyle(fontSize: 6)),
              
              pw.SizedBox(height: 4),
              pw.Divider(thickness: 0.5),

              // Items Header
              pw.Row(
                children: [
                  pw.Expanded(flex: 3, child: pw.Text('ITEM', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold))),
                  pw.Expanded(flex: 1, child: pw.Text('QTY', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold))),
                  pw.Expanded(flex: 1, child: pw.Text('PRICE', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold))),
                  pw.Expanded(flex: 1, child: pw.Text('TOTAL', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold))),
                ],
              ),
              pw.Divider(thickness: 0.5),

              // Items
              ...bill.items.map((item) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    children: [
                      pw.Expanded(flex: 3, child: pw.Text(item.productName, style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold))),
                      pw.Expanded(flex: 1, child: pw.Text(item.quantity.toString(), style: const pw.TextStyle(fontSize: 6))),
                      pw.Expanded(flex: 1, child: pw.Text('${settings.currencySymbol}${item.price}', style: const pw.TextStyle(fontSize: 6))),
                      pw.Expanded(flex: 1, child: pw.Text('${settings.currencySymbol}${item.total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold))),
                    ],
                  ),
                  if (item.dynamicData.isNotEmpty)
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(left: 2, bottom: 2),
                      child: pw.Text(
                        item.dynamicData.entries.map((e) => '${e.key}: ${e.value}').join(' | '),
                        style: pw.TextStyle(fontSize: 5, color: PdfColors.grey700),
                      ),
                    ),
                ],
              )),

              pw.Divider(thickness: 0.5),
              pw.SizedBox(height: 4),

              // Totals
              _buildSummaryRow('Subtotal:', bill.subtotal, settings, fontSize: 6),
              ...bill.extraCharges.entries.where((e) => e.value > 0).map((e) => 
                _buildSummaryRow('${e.key}:', e.value, settings, fontSize: 6)
              ),
              if (bill.discount > 0)
                _buildSummaryRow('Discount:', -bill.discount, settings, fontSize: 6),
              if (bill.tax > 0)
                _buildSummaryRow('Tax (GST):', bill.tax, settings, fontSize: 6),
              
              pw.Divider(thickness: 0.8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL:', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  pw.Text('${settings.currencySymbol}${bill.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                ],
              ),

              if (settings.showSavingsOnReceipt && bill.discount > 0)
                pw.Center(child: pw.Text('You saved ${settings.currencySymbol}${bill.discount.toStringAsFixed(2)}!', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: PdfColors.green))),

              pw.SizedBox(height: 4),
              pw.Center(child: pw.Text('Paid via: ${bill.paymentMethod}', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold))),
              
              if (settings.upiId != null && settings.upiId!.isNotEmpty) ...[
                pw.SizedBox(height: 12),
                pw.Center(child: pw.Text('SCAN TO PAY', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold))),
                pw.SizedBox(height: 4),
                pw.Center(child: pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: 'upi://pay?pa=${settings.upiId}&pn=${settings.shopName}&am=${bill.totalAmount}&cu=INR',
                  width: 50,
                  height: 50,
                )),
              ],

              pw.SizedBox(height: 12),
              pw.Center(child: pw.Text(settings.receiptFooter, style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold))),
              pw.Center(child: pw.Text('ShopOS • Modern Retail Solutions', style: const pw.TextStyle(fontSize: 5, fontStyle: pw.FontStyle.italic))),
            ],
          );
        },
      ),
    );
  }

  static void _addA4Page(pw.Document pdf, Bill bill, ShopSettings settings) {
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(settings.shopName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                      pw.Text(bill.shopType.replaceAll('_', ' ').toUpperCase(), style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                      pw.SizedBox(height: 5),
                      pw.Text(settings.address, style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('Phone: ${settings.contact}', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('INVOICE', style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: PdfColors.grey400)),
                      pw.Text('Invoice #: ${bill.id}', style: const pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Date: ${bill.createdAt.toString().substring(0, 10)}', style: const pw.TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              
              pw.SizedBox(height: 30),
              pw.Divider(thickness: 2, color: PdfColors.blue900),
              pw.SizedBox(height: 10),

              // Customer Info
              if (bill.customerName != null && bill.customerName!.isNotEmpty) ...[
                pw.Text('BILL TO:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                pw.Text(bill.customerName!, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                if (bill.customerPhone != null) pw.Text('Phone: ${bill.customerPhone}', style: const pw.TextStyle(fontSize: 11)),
                pw.SizedBox(height: 20),
              ],

              // Table
              pw.Table(
                border: const pw.TableBorder(bottom: pw.BorderSide(color: PdfColors.grey300), horizontalInside: pw.BorderSide(color: PdfColors.grey100)),
                columnWidths: {
                  0: const pw.FlexColumnWidth(4),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(2),
                  3: const pw.FlexColumnWidth(2),
                },
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                    children: [
                      _pCell('DESCRIPTION', isHeader: true),
                      _pCell('QTY', isHeader: true),
                      _pCell('UNIT PRICE', isHeader: true),
                      _pCell('AMOUNT', isHeader: true),
                    ],
                  ),
                  // Table Rows
                  ...bill.items.map((item) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(item.productName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                            if (item.dynamicData.isNotEmpty)
                              pw.Text(
                                item.dynamicData.entries.map((e) => '${e.key}: ${e.value}').join(' | '),
                                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                              ),
                          ],
                        ),
                      ),
                      _pCell(item.quantity.toString()),
                      _pCell('${settings.currencySymbol}${item.price.toStringAsFixed(2)}'),
                      _pCell('${settings.currencySymbol}${item.total.toStringAsFixed(2)}'),
                    ],
                  )),
                ],
              ),

              pw.Spacer(),

              // Footer Totals
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 2,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('PAYMENT INFORMATION', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                        pw.SizedBox(height: 5),
                        pw.Text('Payment Method: ${bill.paymentMethod}', style: const pw.TextStyle(fontSize: 11)),
                        pw.SizedBox(height: 20),
                        pw.Text('NOTES', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                        pw.Text('Thank you for your business. Please contact us for any queries.', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Column(
                      children: [
                        _buildA4SummaryRow('Subtotal', bill.subtotal, settings),
                        ...bill.extraCharges.entries.where((e) => e.value > 0).map((e) => 
                          _buildA4SummaryRow(e.key, e.value, settings)
                        ),
                        if (bill.discount > 0)
                          _buildA4SummaryRow('Discount', -bill.discount, settings, color: PdfColors.red),
                        if (bill.tax > 0)
                          _buildA4SummaryRow('Tax (GST)', bill.tax, settings),
                        pw.Divider(thickness: 1, color: PdfColors.blue900),
                        pw.Container(
                          padding: const pw.EdgeInsets.all(10),
                          decoration: const pw.BoxDecoration(color: PdfColors.blue900),
                          child: pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text('TOTAL', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 14)),
                              pw.Text('${settings.currencySymbol}${bill.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 14)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  static pw.Widget _pCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: isHeader ? 10 : 11,
          color: isHeader ? PdfColors.blue900 : PdfColors.black,
        ),
        textAlign: isHeader ? pw.TextAlign.left : pw.TextAlign.left,
      ),
    );
  }

  static pw.Widget _buildSummaryRow(String label, double value, ShopSettings settings, {double fontSize = 7}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: fontSize)),
        pw.Text('${settings.currencySymbol}${value.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: fontSize)),
      ],
    );
  }

  static pw.Widget _buildA4SummaryRow(String label, double value, ShopSettings settings, {PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 11)),
          pw.Text(
            '${settings.currencySymbol}${value.toStringAsFixed(2)}',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: color ?? PdfColors.black),
          ),
        ],
      ),
    );
  }
}
