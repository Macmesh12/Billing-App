import 'package:shared_preferences/shared_preferences.dart';

/// Fully local service for document numbering.
/// Provides document numbering, calculation, PDF generation, and stats
/// using only local storage and the Dart calculator.
class ApiService {
  static const String _invoiceCounterKey = 'counter_invoice';
  static const String _receiptCounterKey = 'counter_receipt';
  static const String _waybillCounterKey = 'counter_waybill';

  // ============================================================================
  // Document Number Generation (sequential, persisted via SharedPreferences)
  // ============================================================================

  static Future<String> getNextInvoiceNumber({bool increment = false}) async {
    return _nextNumber('INV', _invoiceCounterKey, increment: increment);
  }

  static Future<String> getNextReceiptNumber({bool increment = false}) async {
    return _nextNumber('RCP', _receiptCounterKey, increment: increment);
  }

  static Future<String> getNextWaybillNumber({bool increment = false}) async {
    return _nextNumber('WBL', _waybillCounterKey, increment: increment);
  }

  static Future<String> _nextNumber(String prefix, String key,
      {bool increment = false}) async {
    final prefs = await SharedPreferences.getInstance();
    int current = prefs.getInt(key) ?? 0;
    int next = current + 1;
    if (increment) {
      await prefs.setInt(key, next);
    }
    final year = DateTime.now().year;
    return '$prefix-$year-${next.toString().padLeft(4, '0')}';
  }

}
