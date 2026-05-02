import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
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
      if (bill.serviceData != null) {
        _addServiceRoll80Page(pdf, bill, settings);
      } else {
        _addRoll80Page(pdf, bill, settings);
      }
    } else {
      _addA4Page(pdf, bill, settings);
    }

    return pdf;
  }

  static void _addServiceRoll80Page(pw.Document pdf, Bill bill, ShopSettings settings) {
    final svc = bill.serviceData!;
    final df = DateFormat('dd-MMM-yyyy');
    final currency = settings.currencySymbol == '₹' ? 'Rs.' : settings.currencySymbol;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // ─── BRANDING ────────────────────────────────────────
              pw.Center(child: pw.Text(settings.shopName.toUpperCase(), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))),
              if (settings.address.isNotEmpty) pw.Center(child: pw.Text(settings.address, style: const pw.TextStyle(fontSize: 5.5), textAlign: pw.TextAlign.center)),
              pw.SizedBox(height: 5),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                decoration: const pw.BoxDecoration(color: PdfColors.black),
                child: pw.Center(child: pw.Text('SERVICE JOB CARD - ACKNOWLEDGMENT', style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white))),
              ),
              pw.SizedBox(height: 8),

              // ─── JOB META DATA ───────────────────────────────────
              pw.Table(
                border: pw.TableBorder.all(width: 0.1, color: PdfColors.grey500),
                children: [
                  pw.TableRow(children: [
                    _tCell('BOOKING DATE', df.format(bill.createdAt)),
                    _tCell('SERVICE ID', bill.id.split('-').last.toUpperCase()),
                  ]),
                  pw.TableRow(children: [
                    _tCell('EXPECTED ON', svc.expectedDate != null ? df.format(svc.expectedDate!) : 'TBD'),
                    _tCell('PRIORITY', svc.priority.toUpperCase()),
                  ]),
                ],
              ),
              pw.SizedBox(height: 8),

              // ─── CUSTOMER SECTION ────────────────────────────────
              _pHeader('CUSTOMER INFORMATION'),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(4),
                decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.1, color: PdfColors.grey500)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('NAME: ${bill.customerName ?? "WALK-IN"}', style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold)),
                    pw.Text('PHONE: ${bill.customerPhone ?? "N/A"}', style: const pw.TextStyle(fontSize: 6.5)),
                  ],
                ),
              ),
              pw.SizedBox(height: 8),

              // ─── DEVICE SPECIFICATIONS ───────────────────────────
              _pHeader('DEVICE SPECIFICATIONS'),
              pw.Table(
                border: pw.TableBorder.all(width: 0.1, color: PdfColors.grey500),
                children: [
                  pw.TableRow(children: [
                    _tCell('BRAND', svc.brand),
                    _tCell('MODEL', svc.model),
                  ]),
                  pw.TableRow(children: [
                    _tCell('SERIAL NO', svc.serialNumber),
                    _tCell('TECHNICIAN', svc.technicianName),
                  ]),
                ],
              ),
              pw.SizedBox(height: 8),

              // ─── PROBLEM DIAGNOSIS ───────────────────────────────
              _pHeader('REPORTED ISSUE & DIAGNOSIS'),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(4),
                decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.1, color: PdfColors.grey500)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(svc.problemTitle.toUpperCase(), style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                    pw.SizedBox(height: 2),
                    pw.Text(svc.problemDescription, style: const pw.TextStyle(fontSize: 6, fontStyle: pw.FontStyle.italic)),
                  ],
                ),
              ),
              pw.SizedBox(height: 8),

              // ─── CONDITION CHECKLIST ─────────────────────────────
              _pHeader('PRE-REPAIR CONDITION CHECKLIST'),
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.1, color: PdfColors.grey500)),
                child: pw.Table(
                  children: _buildModernChecklist(svc.checklist),
                ),
              ),
              pw.SizedBox(height: 8),

              // ─── FINANCIALS ──────────────────────────────────────
              _pHeader('QUOTATION & PAYMENTS'),
              pw.Container(
                padding: const pw.EdgeInsets.all(4),
                decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.1, color: PdfColors.grey500), color: PdfColors.grey50),
                child: pw.Column(
                  children: [
                    _rowVal('Estimated Cost:', svc.estimateAmount, settings),
                    _rowVal('Advance Received:', svc.advanceAmount, settings, bold: true),
                    pw.Divider(thickness: 0.2),
                    _rowVal('Balance Amount:', (bill.totalAmount - svc.advanceAmount).clamp(0, 9999999), settings, bold: true, size: 8.5),
                  ],
                ),
              ),

              // ─── T&C AND SIGN ────────────────────────────────────
              pw.SizedBox(height: 10),
              pw.Text('DISCLAIMER & TERMS:', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold)),
              pw.Text('• Not responsible for data loss. Backup is customer responsibility.\n• 15-day warranty on the specific repair performed only.\n• Goods not collected within 30 days will be disposed of.', 
                style: const pw.TextStyle(fontSize: 5)),
              
              pw.SizedBox(height: 25),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _sBox('CUSTOMER SIGNATURE'),
                  _sBox('AUTHORIZED SIGNATORY'),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Center(child: pw.Text('*** This is a computer generated Job Card ***', style: const pw.TextStyle(fontSize: 4.5))),
            ],
          );
        },
      ),
    );
  }

  static void _addRoll80Page(pw.Document pdf, Bill bill, ShopSettings settings) {
    final currency = settings.currencySymbol == '₹' ? 'Rs.' : settings.currencySymbol;
    final df = DateFormat('dd-MM-yy');
    final tf = DateFormat('hh:mm a');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(child: pw.Text(settings.shopName.toUpperCase(), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))),
              if (settings.receiptHeader.isNotEmpty) pw.Center(child: pw.Text(settings.receiptHeader, style: const pw.TextStyle(fontSize: 6.5))),
              if (settings.address.isNotEmpty) pw.Center(child: pw.Text(settings.address, style: const pw.TextStyle(fontSize: 6), textAlign: pw.TextAlign.center)),
              pw.SizedBox(height: 6),
              pw.Divider(thickness: 0.5, borderStyle: pw.BorderStyle.dashed),

              // Metadata
              pw.Table(
                children: [
                  pw.TableRow(children: [
                    pw.Text('ID: ${bill.id.split('-').last.toUpperCase()}', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold)),
                    pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(df.format(bill.createdAt), style: const pw.TextStyle(fontSize: 6))),
                  ]),
                  pw.TableRow(children: [
                    pw.Text('CUST: ${bill.customerName ?? "WALK-IN"}', style: const pw.TextStyle(fontSize: 6)),
                    pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(tf.format(bill.createdAt), style: const pw.TextStyle(fontSize: 6))),
                  ]),
                ],
              ),
              pw.Divider(thickness: 0.5, borderStyle: pw.BorderStyle.dashed),

              // Items Table
              pw.Table(
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(2),
                },
                children: [
                  pw.TableRow(children: [
                    pw.Text('DESCRIPTION', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold)),
                    pw.Text('QTY', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                    pw.Text('AMOUNT', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
                  ]),
                  ...bill.items.map((item) => pw.TableRow(children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 1),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(item.productName.toUpperCase(), style: const pw.TextStyle(fontSize: 6)),
                          if (item.dynamicData.isNotEmpty)
                            pw.Text(item.dynamicData.values.join(' | '), style: const pw.TextStyle(fontSize: 5, color: PdfColors.grey700)),
                        ],
                      ),
                    ),
                    pw.Text(item.quantity.toString(), style: const pw.TextStyle(fontSize: 6), textAlign: pw.TextAlign.center),
                    pw.Text('$currency${item.total.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 6), textAlign: pw.TextAlign.right),
                  ])),
                ],
              ),
              pw.Divider(thickness: 0.5, borderStyle: pw.BorderStyle.dashed),

              // Totals
              _buildSummaryRow('SUBTOTAL:', bill.subtotal, settings),
              ...bill.extraCharges.entries.where((e) => e.value > 0).map((e) => 
                _buildSummaryRow('${e.key.toUpperCase()}:', e.value, settings)
              ),
              if (bill.discount > 0) _buildSummaryRow('DISCOUNT:', -bill.discount, settings),
              if (bill.tax > 0) _buildSummaryRow('TAX:', bill.tax, settings),
              
              pw.SizedBox(height: 3),
              pw.Container(
                padding: const pw.EdgeInsets.all(3),
                decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('GRAND TOTAL', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    pw.Text('$currency${bill.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),
              pw.SizedBox(height: 5),

              // Payment & QR
              pw.Center(child: pw.Text('PAID VIA: ${bill.paymentMethod.toUpperCase()}', style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold))),
              
              if (settings.upiId != null && settings.upiId!.isNotEmpty) ...[
                pw.SizedBox(height: 8),
                pw.Center(child: pw.Text('SCAN TO PAY', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold))),
                pw.SizedBox(height: 2),
                pw.Center(child: pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: 'upi://pay?pa=${settings.upiId}&pn=${settings.shopName}&am=${bill.totalAmount}&cu=INR',
                  width: 45,
                  height: 45,
                )),
              ],

              pw.SizedBox(height: 10),
              if (settings.receiptFooter.isNotEmpty) pw.Center(child: pw.Text(settings.receiptFooter, style: const pw.TextStyle(fontSize: 5.5), textAlign: pw.TextAlign.center)),
              pw.SizedBox(height: 5),
              pw.Center(child: pw.Text('THANK YOU FOR SHOPPING!', style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold))),
            ],
          );
        },
      ),
    );
  }

  static void _addA4Page(pw.Document pdf, Bill bill, ShopSettings settings) {
    final currency = settings.currencySymbol == '₹' ? 'Rs.' : settings.currencySymbol;
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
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
                      pw.Text(settings.shopName, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                      pw.Text(bill.shopType.replaceAll('_', ' ').toUpperCase(), style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                      pw.SizedBox(height: 4),
                      pw.Text(settings.address, style: const pw.TextStyle(fontSize: 9)),
                      pw.Text('Ph: ${settings.contact}', style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('INVOICE', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.grey300)),
                      pw.Text('No: ${bill.id.split('-').last.toUpperCase()}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Date: ${bill.createdAt.toString().substring(0, 10)}', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
              
              pw.SizedBox(height: 20),
              pw.Divider(thickness: 1, color: PdfColors.blue900),
              pw.SizedBox(height: 15),

              // Customer Info
              if (bill.customerName != null && bill.customerName!.isNotEmpty) ...[
                pw.Text('BILL TO:', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                pw.Text(bill.customerName!, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                if (bill.customerPhone != null) pw.Text('Ph: ${bill.customerPhone}', style: const pw.TextStyle(fontSize: 10)),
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
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                    children: [
                      _pCell('DESCRIPTION', isHeader: true),
                      _pCell('QTY', isHeader: true),
                      _pCell('PRICE', isHeader: true),
                      _pCell('AMOUNT', isHeader: true),
                    ],
                  ),
                  ...bill.items.map((item) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(item.productName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                            if (item.dynamicData.isNotEmpty)
                              pw.Text(
                                item.dynamicData.entries.map((e) => '${e.key}: ${e.value}').join(' | '),
                                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                              ),
                          ],
                        ),
                      ),
                      _pCell(item.quantity.toString()),
                      _pCell('$currency${item.price.toStringAsFixed(2)}'),
                      _pCell('$currency${item.total.toStringAsFixed(2)}'),
                    ],
                  )),
                ],
              ),

              pw.SizedBox(height: 20),

              // Footer Totals
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 2,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('PAYMENT DETAILS', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                        pw.Text('Method: ${bill.paymentMethod}', style: const pw.TextStyle(fontSize: 10)),
                        pw.SizedBox(height: 15),
                        pw.Text('TERMS:', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                        pw.Text('Thank you for your business!', style: const pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Column(
                      children: [
                        _buildA4SummaryRow('Subtotal', bill.subtotal, currency),
                        ...bill.extraCharges.entries.where((e) => e.value > 0).map((e) => 
                          _buildA4SummaryRow(e.key, e.value, currency)
                        ),
                        if (bill.discount > 0)
                          _buildA4SummaryRow('Discount', -bill.discount, currency, color: PdfColors.red),
                        if (bill.tax > 0)
                          _buildA4SummaryRow('Tax (GST)', bill.tax, currency),
                        pw.Divider(thickness: 1, color: PdfColors.blue900),
                        pw.Container(
                          padding: const pw.EdgeInsets.all(8),
                          decoration: const pw.BoxDecoration(color: PdfColors.blue900),
                          child: pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text('TOTAL', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 12)),
                              pw.Text('$currency${bill.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 12)),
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

  static List<pw.TableRow> _buildModernChecklist(Map<String, bool> checklist) {
    final List<pw.TableRow> rows = [];
    final entries = checklist.entries.toList();
    for (int i = 0; i < entries.length; i += 3) {
      rows.add(pw.TableRow(
        children: [
          _cItem(entries[i]),
          if (i + 1 < entries.length) _cItem(entries[i + 1]) else pw.SizedBox(),
          if (i + 2 < entries.length) _cItem(entries[i + 2]) else pw.SizedBox(),
        ],
      ));
    }
    return rows;
  }

  static pw.Widget _cItem(MapEntry<String, bool> entry) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(1),
      child: pw.Text('${entry.key}: ${entry.value ? "YES" : "NO"}', style: const pw.TextStyle(fontSize: 5)),
    );
  }

  static pw.Widget _pHeader(String title) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
      decoration: const pw.BoxDecoration(color: PdfColors.grey200),
      child: pw.Text(title, style: pw.TextStyle(fontSize: 5.5, fontWeight: pw.FontWeight.bold, letterSpacing: 0.5)),
    );
  }

  static pw.Widget _tCell(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(3),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 4.5, color: PdfColors.grey700)),
          pw.Text(value.toUpperCase(), style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold)),
        ],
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
          fontSize: isHeader ? 9 : 10,
          color: isHeader ? PdfColors.blue900 : PdfColors.black,
        ),
      ),
    );
  }

  static pw.Widget _buildA4SummaryRow(String label, double value, String currency, {PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(
            '$currency${value.toStringAsFixed(2)}',
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: color ?? PdfColors.black),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryRow(String label, double value, ShopSettings settings, {bool bold = false}) {
    final currency = settings.currencySymbol == '₹' ? 'Rs.' : settings.currencySymbol;
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 7, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text('$currency${value.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 7, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    );
  }

  static pw.Widget _rowVal(String label, double val, ShopSettings settings, {bool bold = false, double size = 7}) {
    final currency = settings.currencySymbol == '₹' ? 'Rs.' : settings.currencySymbol;
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: size, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text('$currency${val.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: size, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    );
  }

  static pw.Widget _sBox(String label) {
    return pw.Column(
      children: [
        pw.Container(width: 50, height: 0.1, color: PdfColors.black),
        pw.SizedBox(height: 2),
        pw.Text(label, style: const pw.TextStyle(fontSize: 5)),
      ],
    );
  }
}
