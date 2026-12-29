import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JobCardService {
  static const _dateKey = 'job_card_order_date';
  static const _numberKey = 'job_card_order_number';
  static const _recentTypesKey = 'job_card_recent_types';

  static Future<String> nextOrderNumberPreview() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final storedDate = prefs.getString(_dateKey);
    final next = storedDate == today ? (prefs.getInt(_numberKey) ?? 0) + 1 : 1;
    return next.toString().padLeft(4, '0');
  }

  static Future<String> reserveNextOrderNumber() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final storedDate = prefs.getString(_dateKey);
    final next = storedDate == today ? (prefs.getInt(_numberKey) ?? 0) + 1 : 1;
    await prefs.setString(_dateKey, today);
    await prefs.setInt(_numberKey, next);
    return next.toString().padLeft(4, '0');
  }

  static Future<List<String>> recentWorkTypes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentTypesKey) ?? [];
  }

  static Future<void> rememberWorkType(String type) async {
    final prefs = await SharedPreferences.getInstance();
    final recent = prefs.getStringList(_recentTypesKey) ?? [];
    recent.remove(type);
    recent.insert(0, type);
    await prefs.setStringList(_recentTypesKey, recent.take(24).toList());
  }
}
