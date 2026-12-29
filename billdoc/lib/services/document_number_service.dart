import 'dart:io';

enum DocumentType {
  invoice('SPQINV'),
  receipt('SPQREC'),
  waybill('SPQWAY'),
  salesQuotation('SPQ');

  const DocumentType(this.prefix);

  final String prefix;
}

/// Generates document numbers from the files already saved by BillDoc.
///
/// Numbers are scoped to the current PC date (year and month). Both the
/// finalized billing folder and the draft folder are scanned so a new draft
/// cannot reuse a number that is already in progress.
class DocumentNumberService {
  static final Map<String, int> _reservedNumbers = {};

  static Future<String> nextNumber({
    required DocumentType type,
    String billingPath = '',
    String draftPath = '',
  }) async {
    final now = DateTime.now();
    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final key = '${type.prefix}/$year/$month';

    final highestSaved = await _highestSavedNumber(
      type: type,
      year: year,
      month: month,
      roots: {billingPath, draftPath},
    );
    final next = [highestSaved + 1, (_reservedNumbers[key] ?? 0) + 1].reduce(
      (a, b) => a > b ? a : b,
    );
    _reservedNumbers[key] = next;

    return '$key/${next.toString().padLeft(4, '0')}';
  }

  /// Builds a safe default filename while preserving the readable number.
  /// Slashes in the displayed number become hyphens on disk.
  static String fileName({
    required String number,
    required String customerName,
    required String extension,
  }) {
    final safeNumber = number.replaceAll('/', '-');
    final firstName = customerName.trim().isEmpty
        ? ''
        : customerName.trim().split(RegExp(r'\s+')).first;
    final safeFirstName = firstName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final stem = safeFirstName.isEmpty ? safeNumber : '${safeNumber}_$safeFirstName';
    return '$stem.$extension';
  }

  static Future<int> _highestSavedNumber({
    required DocumentType type,
    required String year,
    required String month,
    required Set<String> roots,
  }) async {
    final pattern = RegExp(
      '(?:^|[^A-Z0-9])${type.prefix}[/_-]$year[/_-]$month[/_-](\\d{4})(?:[^0-9]|\$)',
      caseSensitive: false,
    );
    var highest = 0;

    for (final root in roots.where((path) => path.isNotEmpty)) {
      final directory = Directory(root);
      if (!await directory.exists()) continue;

      await for (final entity in directory.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;

        highest = _maxMatch(highest, pattern, entity.uri.pathSegments.last);
        if (entity.path.toLowerCase().endsWith('.json')) {
          try {
            highest = _maxMatch(highest, pattern, await entity.readAsString());
          } catch (_) {
            // A file can be in use or unreadable; other saved files still count.
          }
        }
      }
    }
    return highest;
  }

  static int _maxMatch(int current, RegExp pattern, String value) {
    final match = pattern.firstMatch(value);
    if (match == null) return current;
    final number = int.tryParse(match.group(1) ?? '') ?? 0;
    return number > current ? number : current;
  }
}
