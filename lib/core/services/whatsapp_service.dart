import 'package:url_launcher/url_launcher.dart';
import 'package:shop_managment_system/features/billing/domain/entities/bill.dart';

class WhatsAppService {
  static Future<void> shareInvoice(Bill bill, {String? shopName}) async {
    if (bill.customerPhone == null || bill.customerPhone!.isEmpty) return;

    final phone = bill.customerPhone!.replaceAll(RegExp(r'\D'), '');
    final cleanPhone = phone.length == 10 ? '91$phone' : phone; // Default to India if 10 digits

    final message = '''
Hello ${bill.customerName ?? 'Customer'},
Thank you for shopping at ${shopName ?? 'our store'}!

🛍️ *Order Summary*
ID: ${bill.id}
Total Items: ${bill.items.length}
*Total Amount: ₹${bill.totalAmount.toStringAsFixed(2)}*

Payment Method: ${bill.paymentMethod}
Date: ${bill.createdAt.toString().substring(0, 16)}

Have a great day!
''';

    final url = 'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }
}
