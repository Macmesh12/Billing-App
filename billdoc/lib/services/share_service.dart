import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ShareService {
  static Future<void> showWhatsAppShare(
    BuildContext context, {
    required String documentType,
    required String documentNumber,
    required String customerName,
    String recipientPhone = '',
  }) async {
    final message = [
      'Hello${customerName.trim().isEmpty ? '' : ' $customerName'},',
      '',
      'Your $documentType is ready.',
      'Document No: $documentNumber',
      '',
      'Thank you.',
    ].join('\n');

    final phone = normalizePhone(recipientPhone);
    final destination = phone.isEmpty
        ? 'https://wa.me/'
        : 'https://wa.me/$phone';
    final uri = Uri.parse('$destination?text=${Uri.encodeComponent(message)}');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp')));
    }
  }

  static String normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10 && digits.startsWith('0')) {
      return '233${digits.substring(1)}';
    }
    return digits;
  }
}
