import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'pdf_service.dart';

class ShareService {
  static Future<void> showWhatsAppShare(
    BuildContext context, {
    required Uint8List pdfBytes,
    required String fileName,
    String recipientPhone = '',
  }) async {
    if (defaultTargetPlatform == TargetPlatform.linux) {
      await _openLinuxWhatsApp(
        context,
        recipientPhone: recipientPhone,
        pdfBytes: pdfBytes,
        fileName: fileName,
      );
      return;
    }

    try {
      if (kIsWeb) {
        final sharedFile = XFile.fromData(
          pdfBytes,
          name: fileName,
          mimeType: 'application/pdf',
        );
        await Share.shareXFiles([sharedFile]);
      } else {
        final temporaryDirectory = await getTemporaryDirectory();
        final pdfPath = await PdfService.savePdfFile(
          pdfBytes,
          fileName,
          directory: temporaryDirectory.path,
        );
        await Share.shareXFiles(
          [XFile(pdfPath, name: fileName, mimeType: 'application/pdf')],
          fileNameOverrides: [fileName],
        );
      }
    } catch (_) {
      final phone = normalizePhone(recipientPhone);
      final opened = await _openWhatsAppChat(phone);
      if (opened || !context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp')));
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

  static Future<void> _openLinuxWhatsApp(
    BuildContext context, {
    required String recipientPhone,
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    try {
      final savedPath = await PdfService.savePdfFile(pdfBytes, fileName);
      final phone = normalizePhone(recipientPhone);
      final opened = await _openWhatsAppChat(phone);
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
