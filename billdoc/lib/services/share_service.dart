import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'pdf_service.dart';

class ShareService {
  static Future<void> showWhatsAppShare(
    BuildContext context, {
    required String documentType,
    required String documentNumber,
    required String customerName,
    required Uint8List pdfBytes,
    required String fileName,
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

    if (defaultTargetPlatform == TargetPlatform.linux) {
      await _openLinuxWhatsApp(
        context,
        message: message,
        recipientPhone: recipientPhone,
        pdfBytes: pdfBytes,
        fileName: fileName,
      );
      return;
    }

    try {
      await Share.shareXFiles(
        [XFile.fromData(pdfBytes, mimeType: 'application/pdf')],
        fileNameOverrides: [fileName],
        text: message,
        subject: '$documentType $documentNumber',
      );
    } catch (_) {
      final phone = normalizePhone(recipientPhone);
      final destination = phone.isEmpty
          ? 'https://wa.me/'
          : 'https://wa.me/$phone';
      final uri = Uri.parse(
        '$destination?text=${Uri.encodeComponent(message)}',
      );
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (opened || !context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp')));
    }
  }

  static Future<void> _openLinuxWhatsApp(
    BuildContext context, {
    required String message,
    required String recipientPhone,
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    try {
      final savedPath = await PdfService.savePdfFile(pdfBytes, fileName);
      final phone = normalizePhone(recipientPhone);
      final destination = phone.isEmpty
          ? 'https://wa.me/'
          : 'https://wa.me/$phone';
      final uri = Uri.parse(
        '$destination?text=${Uri.encodeComponent(message)}',
      );
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            opened
                ? 'WhatsApp opened. PDF saved at $savedPath; attach it in the chat.'
                : 'PDF saved at $savedPath, but WhatsApp could not be opened.',
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not prepare PDF for WhatsApp: $error')),
      );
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
