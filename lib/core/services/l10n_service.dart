import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Language { en, ta }

class L10n {
  final Language lang;
  L10n(this.lang);

  static final Map<Language, Map<String, String>> _values = {
    Language.en: {
      'dashboard': 'Dashboard',
      'billing': 'Billing',
      'inventory': 'Inventory',
      'customers': 'Customers',
      'reports': 'Reports',
      'expenses': 'Expenses',
      'settings': 'Settings',
      'staff': 'Staff Management',
      'hardware': 'Hardware Hub',
      'udhaar': 'Udhaar / Credit',
      'logout': 'Logout',
      'total_sales': 'Today\'s Sales',
      'transactions': 'Transactions',
      'low_stock': 'Low Stock Items',
      'add_product': 'Add Product',
      'bulk_import': 'Bulk Import',
      'net_profit': 'Net Profit',
      'gross_profit': 'Gross Profit',
      'search': 'Search...',
      'checkout': 'Checkout',
      'pay_now': 'Pay Now',
      'sync_cloud': 'Sync Cloud',
    },
    Language.ta: {
      'dashboard': 'முகப்பு',
      'billing': 'பில்லிங்',
      'inventory': 'சரக்கு மேலாண்மை',
      'customers': 'வாடிக்கையாளர்கள்',
      'reports': 'அறிக்கைகள்',
      'expenses': 'செலவுகள்',
      'settings': 'அமைப்புகள்',
      'staff': 'பணியாளர் மேலாண்மை',
      'hardware': 'வன்பொருள் மையம்',
      'udhaar': 'உதார் / கடன்',
      'logout': 'வெளியேறு',
      'total_sales': 'இன்றைய விற்பனை',
      'transactions': 'பரிவர்த்தனைகள்',
      'low_stock': 'குறைவான இருப்பு',
      'add_product': 'பொருளைச் சேர்',
      'bulk_import': 'மொத்தமாகச் சேர்',
      'net_profit': 'நிகர லாபம்',
      'gross_profit': 'மொத்த லாபம்',
      'search': 'தேடுக...',
      'checkout': 'பணம் செலுத்து',
      'pay_now': 'பணம் செலுத்து',
      'sync_cloud': 'மேகக்கணி ஒத்திசைவு',
    }
  };

  String tr(String key) => _values[lang]?[key] ?? key;
}

final l10nProvider = StateNotifierProvider<L10nNotifier, L10n>((ref) {
  return L10nNotifier();
});

class L10nNotifier extends StateNotifier<L10n> {
  L10nNotifier() : super(L10n(Language.en));

  void setLanguage(Language lang) {
    state = L10n(lang);
  }

  void toggleLanguage() {
    state = L10n(state.lang == Language.en ? Language.ta : Language.en);
  }
}
