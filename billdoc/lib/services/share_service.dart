import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:super_clipboard/super_clipboard.dart';
import 'package:url_launcher/url_launcher.dart';
import 'pdf_service.dart';

class ShareService {
  static Future<void> showWhatsAppShare(
    BuildContext context, {
    required Uint8List pdfBytes,
    required String fileName,
    String recipientPhone = '',
  }) async {
    try {
      if (kIsWeb) {
        final phone = normalizePhone(recipientPhone);
        final opened = await _openWhatsAppChat(phone);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              opened
                  ? 'WhatsApp opened. Download the PDF and attach it in the chat.'
                  : 'Could not open WhatsApp.',
            ),
          ),
        );
      } else {
        await _openWhatsAppWithSavedPdf(
          context,
          recipientPhone: recipientPhone,
          pdfBytes: pdfBytes,
          fileName: fileName,
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(content: Text('Could not open WhatsApp: $error')),
      );
    }
  }

  static Future<bool> _openWhatsAppChat(String phone) async {
    final directUri = phone.isEmpty
        ? Uri.parse('whatsapp://send')
        : Uri.parse('whatsapp://send?phone=$phone');
    if (await launchUrl(directUri, mode: LaunchMode.externalApplication)) {
      return true;
    }

    final webUri = phone.isEmpty
        ? Uri.parse('https://wa.me/')
        : Uri.parse('https://wa.me/$phone');
    return launchUrl(webUri, mode: LaunchMode.externalApplication);
  }

  static Future<void> _openWhatsAppWithSavedPdf(
    BuildContext context, {
    required String recipientPhone,
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    try {
      final savedPath = await PdfService.savePdfFile(pdfBytes, fileName);
      var copiedToClipboard = false;
      try {
        final clipboard = SystemClipboard.instance;
        if (clipboard != null) {
          final item = DataWriterItem(suggestedName: fileName);
          item.add(Formats.fileUri(Uri.file(savedPath)));
          await clipboard.write([item]);
          copiedToClipboard = true;
        }
      } catch (_) {
        // Opening WhatsApp is still useful if the platform rejects file copy.
      }
      final phone = normalizePhone(recipientPhone);
      final opened = await _openWhatsAppChat(phone);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            opened
                ? copiedToClipboard
                    ? 'WhatsApp opened. Paste the PDF into the chat with Ctrl+V.'
                    : 'WhatsApp opened. PDF saved at $savedPath; attach it in the chat.'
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
