import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as path;
import '../models/invoice.dart';
import '../models/receipt.dart';
import '../models/waybill.dart';
import 'document_number_service.dart';

class StorageService {
  // Save invoice draft to file
  static Future<void> saveInvoiceDraft(
    Invoice invoice,
    String draftPath,
  ) async {
    if (draftPath.isEmpty) return;

    try {
      final dir = Directory(path.join(draftPath, 'invoices', 'drafts'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final filename = DocumentNumberService.fileName(
        number: invoice.invoiceNumber,
        customerName: invoice.customerName,
        extension: 'json',
      );
      final file = File(path.join(dir.path, filename));
      final json = {
        'invoiceNumber': invoice.invoiceNumber,
        'date': invoice.date,
        'dueDate': invoice.dueDate,
        'customerName': invoice.customerName,
        'issuer': invoice.issuer,
        'items': invoice.items
            .map(
              (item) => {
                'description': item.description,
                'quantity': item.quantity,
                'unitPrice': item.unitPrice,
                'discount': item.discount,
              },
            )
            .toList(),
        'subtotalOverride': invoice.subtotalOverride,
        'grandTotalOverride': invoice.grandTotalOverride,
      };

      await file.writeAsString(jsonEncode(json));
    } catch (e) {
      print('Error saving invoice draft: $e');
      rethrow;
    }
  }

  // Save invoice to recents (finalized)
  static Future<void> saveInvoiceToRecents(
    Invoice invoice,
    String exportPath,
  ) async {
    if (exportPath.isEmpty) return;

    try {
      final dir = Directory(path.join(exportPath, 'invoices'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final filename = DocumentNumberService.fileName(
        number: invoice.invoiceNumber,
        customerName: invoice.customerName,
        extension: 'json',
      );
      final file = File(path.join(dir.path, filename));
      final json = {
        'invoiceNumber': invoice.invoiceNumber,
        'date': invoice.date,
        'dueDate': invoice.dueDate,
        'customerName': invoice.customerName,
        'issuer': invoice.issuer,
        'items': invoice.items
            .map(
              (item) => {
                'description': item.description,
                'quantity': item.quantity,
                'unitPrice': item.unitPrice,
                'discount': item.discount,
              },
            )
            .toList(),
        'subtotalOverride': invoice.subtotalOverride,
        'grandTotalOverride': invoice.grandTotalOverride,
      };

      await file.writeAsString(jsonEncode(json));
    } catch (e) {
      print('Error saving invoice: $e');
      rethrow;
    }
  }

  // Load invoice drafts from file system
  static Future<List<Invoice>> loadInvoiceDrafts(String draftPath) async {
    if (draftPath.isEmpty) return [];

    try {
      final dir = Directory(path.join(draftPath, 'invoices', 'drafts'));
      if (!await dir.exists()) {
        return [];
      }

      final files = await dir
          .list()
          .where((f) => f.path.endsWith('.json'))
          .toList();
      final invoices = <Invoice>[];

      for (var file in files) {
        try {
          final content = await File(file.path).readAsString();
          final json = jsonDecode(content);
          final items =
              (json['items'] as List?)
                  ?.map(
                    (item) => InvoiceItem(
                      description: item['description'] ?? '',
                      quantity: item['quantity'] ?? 1,
                      unitPrice: (item['unitPrice'] ?? 0).toDouble(),
                      discount: (item['discount'] ?? 0).toDouble(),
                    ),
                  )
                  .toList() ??
              [];

          invoices.add(
            Invoice(
              invoiceNumber: json['invoiceNumber'] ?? '',
              date: json['date'] ?? '',
              dueDate: json['dueDate'] ?? '',
              customerName: json['customerName'] ?? '',
              issuer: json['issuer'] ?? '',
              items: items,
              subtotalOverride: json['subtotalOverride']?.toDouble(),
              grandTotalOverride: json['grandTotalOverride']?.toDouble(),
            ),
          );
        } catch (e) {
          print('Error loading invoice file ${file.path}: $e');
        }
      }

      // Sort by modification time (newest first)
      invoices.sort((a, b) => b.date.compareTo(a.date));
      return invoices;
    } catch (e) {
      print('Error loading invoice drafts: $e');
      return [];
    }
  }

  // Load recent invoices
  static Future<List<Invoice>> loadRecentInvoices(String exportPath) async {
    if (exportPath.isEmpty) return [];

    try {
      final dir = Directory(path.join(exportPath, 'invoices'));
      if (!await dir.exists()) {
        return [];
      }

      final files = await dir
          .list()
          .where((f) => f.path.endsWith('.json'))
          .toList();
      final invoices = <Invoice>[];

      for (var file in files) {
        try {
          final content = await File(file.path).readAsString();
          final json = jsonDecode(content);
          final items =
              (json['items'] as List?)
                  ?.map(
                    (item) => InvoiceItem(
                      description: item['description'] ?? '',
                      quantity: item['quantity'] ?? 1,
                      unitPrice: (item['unitPrice'] ?? 0).toDouble(),
                      discount: (item['discount'] ?? 0).toDouble(),
                    ),
                  )
                  .toList() ??
              [];

          invoices.add(
            Invoice(
              invoiceNumber: json['invoiceNumber'] ?? '',
              date: json['date'] ?? '',
              dueDate: json['dueDate'] ?? '',
              customerName: json['customerName'] ?? '',
              issuer: json['issuer'] ?? '',
              items: items,
              subtotalOverride: json['subtotalOverride']?.toDouble(),
              grandTotalOverride: json['grandTotalOverride']?.toDouble(),
            ),
          );
        } catch (e) {
          print('Error loading invoice file ${file.path}: $e');
        }
      }

      invoices.sort((a, b) => b.date.compareTo(a.date));
      return invoices;
    } catch (e) {
      print('Error loading recent invoices: $e');
      return [];
    }
  }

  // Save receipt draft
  static Future<void> saveReceiptDraft(
    Receipt receipt,
    String draftPath,
  ) async {
    if (draftPath.isEmpty) return;

    try {
      final dir = Directory(path.join(draftPath, 'receipts', 'drafts'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final filename = DocumentNumberService.fileName(
        number: receipt.receiptNumber,
        customerName: receipt.customerName,
        extension: 'json',
      );
      final file = File(path.join(dir.path, filename));
      await file.writeAsString(jsonEncode(receipt.toJson()));
    } catch (e) {
      print('Error saving receipt draft: $e');
      rethrow;
    }
  }

  // Save receipt to recents
  static Future<void> saveReceiptToRecents(
    Receipt receipt,
    String exportPath,
  ) async {
    if (exportPath.isEmpty) return;

    try {
      final dir = Directory(path.join(exportPath, 'receipts'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final filename = DocumentNumberService.fileName(
        number: receipt.receiptNumber,
        customerName: receipt.customerName,
        extension: 'json',
      );
      final file = File(path.join(dir.path, filename));
      await file.writeAsString(jsonEncode(receipt.toJson()));
    } catch (e) {
      print('Error saving receipt: $e');
      rethrow;
    }
  }

  // Load receipt drafts
  static Future<List<Receipt>> loadReceiptDrafts(String draftPath) async {
    if (draftPath.isEmpty) return [];

    try {
      final dir = Directory(path.join(draftPath, 'receipts', 'drafts'));
      if (!await dir.exists()) {
        return [];
      }

      final files = await dir
          .list()
          .where((f) => f.path.endsWith('.json'))
          .toList();
      final receipts = <Receipt>[];

      for (var file in files) {
        try {
          final content = await File(file.path).readAsString();
          final json = jsonDecode(content);
          receipts.add(Receipt.fromJson(json));
        } catch (e) {
          print('Error loading receipt file ${file.path}: $e');
        }
      }

      receipts.sort((a, b) => b.date.compareTo(a.date));
      return receipts;
    } catch (e) {
      print('Error loading receipt drafts: $e');
      return [];
    }
  }

  // Load recent receipts
  static Future<List<Receipt>> loadRecentReceipts(String exportPath) async {
    if (exportPath.isEmpty) return [];

    try {
      final dir = Directory(path.join(exportPath, 'receipts'));
      if (!await dir.exists()) {
        return [];
      }

      final files = await dir
          .list()
          .where((f) => f.path.endsWith('.json'))
          .toList();
      final receipts = <Receipt>[];

      for (var file in files) {
        try {
          final content = await File(file.path).readAsString();
          final json = jsonDecode(content);
          receipts.add(Receipt.fromJson(json));
        } catch (e) {
          print('Error loading receipt file ${file.path}: $e');
        }
      }

      receipts.sort((a, b) => b.date.compareTo(a.date));
      return receipts;
    } catch (e) {
      print('Error loading recent receipts: $e');
      return [];
    }
  }

  // Save waybill draft
  static Future<void> saveWaybillDraft(
    Waybill waybill,
    String draftPath,
  ) async {
    if (draftPath.isEmpty) return;

    try {
      final dir = Directory(path.join(draftPath, 'waybills', 'drafts'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final filename = DocumentNumberService.fileName(
        number: waybill.waybillNumber,
        customerName: waybill.consigneeName,
        extension: 'json',
      );
      final file = File(path.join(dir.path, filename));
      final json = {
        'waybillNumber': waybill.waybillNumber,
        'date': waybill.date,
        'issuer': waybill.issuer,
        'shipperName': waybill.shipperName,
        'shipperAddress': waybill.shipperAddress,
        'shipperCity': waybill.shipperCity,
        'shipperPhone': waybill.shipperPhone,
        'consigneeName': waybill.consigneeName,
        'consigneeAddress': waybill.consigneeAddress,
        'consigneeCity': waybill.consigneeCity,
        'consigneePhone': waybill.consigneePhone,
        'originLocation': waybill.originLocation,
        'destinationLocation': waybill.destinationLocation,
        'carrierName': waybill.carrierName,
        'vehicleNumber': waybill.vehicleNumber,
        'driverName': waybill.driverName,
        'driverPhone': waybill.driverPhone,
        'items': waybill.items.map((item) => item.toJson()).toList(),
        'specialInstructions': waybill.specialInstructions,
      };

      await file.writeAsString(jsonEncode(json));
    } catch (e) {
      print('Error saving waybill draft: $e');
      rethrow;
    }
  }

  // Save waybill to recents
  static Future<void> saveWaybillToRecents(
    Waybill waybill,
    String exportPath,
  ) async {
    if (exportPath.isEmpty) return;

    try {
      final dir = Directory(path.join(exportPath, 'waybills'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final filename = DocumentNumberService.fileName(
        number: waybill.waybillNumber,
        customerName: waybill.consigneeName,
        extension: 'json',
      );
      final file = File(path.join(dir.path, filename));
      final json = {
        'waybillNumber': waybill.waybillNumber,
        'date': waybill.date,
        'issuer': waybill.issuer,
        'shipperName': waybill.shipperName,
        'shipperAddress': waybill.shipperAddress,
        'shipperCity': waybill.shipperCity,
        'shipperPhone': waybill.shipperPhone,
        'consigneeName': waybill.consigneeName,
        'consigneeAddress': waybill.consigneeAddress,
        'consigneeCity': waybill.consigneeCity,
        'consigneePhone': waybill.consigneePhone,
        'originLocation': waybill.originLocation,
        'destinationLocation': waybill.destinationLocation,
        'carrierName': waybill.carrierName,
        'vehicleNumber': waybill.vehicleNumber,
        'driverName': waybill.driverName,
        'driverPhone': waybill.driverPhone,
        'items': waybill.items.map((item) => item.toJson()).toList(),
        'specialInstructions': waybill.specialInstructions,
      };

      await file.writeAsString(jsonEncode(json));
    } catch (e) {
      print('Error saving waybill: $e');
      rethrow;
    }
  }

  // Load waybill drafts
  static Future<List<Waybill>> loadWaybillDrafts(String draftPath) async {
    if (draftPath.isEmpty) return [];

    try {
      final dir = Directory(path.join(draftPath, 'waybills', 'drafts'));
      if (!await dir.exists()) {
        return [];
      }

      final files = await dir
          .list()
          .where((f) => f.path.endsWith('.json'))
          .toList();
      final waybills = <Waybill>[];

      for (var file in files) {
        try {
          final content = await File(file.path).readAsString();
          final json = jsonDecode(content);
          final items =
              (json['items'] as List?)
                  ?.map(
                    (item) => WaybillItem(
                      description: item['description'] ?? '',
                      quantity: item['quantity'] ?? 1,
                      weight: (item['weight'] ?? 0).toDouble(),
                      unit: item['unit'] ?? 'kg',
                    ),
                  )
                  .toList() ??
              [];

          waybills.add(
            Waybill(
              waybillNumber: json['waybillNumber'] ?? '',
              date: json['date'] ?? '',
              issuer: json['issuer'] ?? '',
              shipperName: json['shipperName'] ?? '',
              shipperAddress: json['shipperAddress'] ?? '',
              shipperCity: json['shipperCity'] ?? '',
              shipperPhone: json['shipperPhone'] ?? '',
              consigneeName: json['consigneeName'] ?? '',
              consigneeAddress: json['consigneeAddress'] ?? '',
              consigneeCity: json['consigneeCity'] ?? '',
              consigneePhone: json['consigneePhone'] ?? '',
              originLocation: json['originLocation'] ?? '',
              destinationLocation: json['destinationLocation'] ?? '',
              carrierName: json['carrierName'] ?? '',
              vehicleNumber: json['vehicleNumber'] ?? '',
              driverName: json['driverName'] ?? '',
              driverPhone: json['driverPhone'] ?? '',
              items: items,
              specialInstructions: json['specialInstructions'] ?? '',
            ),
          );
        } catch (e) {
          print('Error loading waybill file ${file.path}: $e');
        }
      }

      waybills.sort((a, b) => b.date.compareTo(a.date));
      return waybills;
    } catch (e) {
      print('Error loading waybill drafts: $e');
      return [];
    }
  }

  // Load recent waybills
  static Future<List<Waybill>> loadRecentWaybills(String exportPath) async {
    if (exportPath.isEmpty) return [];

    try {
      final dir = Directory(path.join(exportPath, 'waybills'));
      if (!await dir.exists()) {
        return [];
      }

      final files = await dir
          .list()
          .where((f) => f.path.endsWith('.json'))
          .toList();
      final waybills = <Waybill>[];

      for (var file in files) {
        try {
          final content = await File(file.path).readAsString();
          final json = jsonDecode(content);
          final items =
              (json['items'] as List?)
                  ?.map(
                    (item) => WaybillItem(
                      description: item['description'] ?? '',
                      quantity: item['quantity'] ?? 1,
                      weight: (item['weight'] ?? 0).toDouble(),
                      unit: item['unit'] ?? 'kg',
                    ),
                  )
                  .toList() ??
              [];

          waybills.add(
            Waybill(
              waybillNumber: json['waybillNumber'] ?? '',
              date: json['date'] ?? '',
              issuer: json['issuer'] ?? '',
              shipperName: json['shipperName'] ?? '',
              shipperAddress: json['shipperAddress'] ?? '',
              shipperCity: json['shipperCity'] ?? '',
              shipperPhone: json['shipperPhone'] ?? '',
              consigneeName: json['consigneeName'] ?? '',
              consigneeAddress: json['consigneeAddress'] ?? '',
              consigneeCity: json['consigneeCity'] ?? '',
              consigneePhone: json['consigneePhone'] ?? '',
              originLocation: json['originLocation'] ?? '',
              destinationLocation: json['destinationLocation'] ?? '',
              carrierName: json['carrierName'] ?? '',
              vehicleNumber: json['vehicleNumber'] ?? '',
              driverName: json['driverName'] ?? '',
              driverPhone: json['driverPhone'] ?? '',
              items: items,
              specialInstructions: json['specialInstructions'] ?? '',
            ),
          );
        } catch (e) {
          print('Error loading waybill file ${file.path}: $e');
        }
      }

      waybills.sort((a, b) => b.date.compareTo(a.date));
      return waybills;
    } catch (e) {
      print('Error loading recent waybills: $e');
      return [];
    }
  }

  // Delete draft file
  static Future<void> deleteInvoiceDraft(
    Invoice invoice,
    String draftPath,
  ) async {
    if (draftPath.isEmpty) return;
    try {
      final file = File(
        path.join(
          draftPath,
          'invoices',
          'drafts',
          DocumentNumberService.fileName(
            number: invoice.invoiceNumber,
            customerName: invoice.customerName,
            extension: 'json',
          ),
        ),
      );
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting invoice draft: $e');
    }
  }

  static Future<void> deleteReceiptDraft(
    Receipt receipt,
    String draftPath,
  ) async {
    if (draftPath.isEmpty) return;
    try {
      final file = File(
        path.join(
          draftPath,
          'receipts',
          'drafts',
          DocumentNumberService.fileName(
            number: receipt.receiptNumber,
            customerName: receipt.customerName,
            extension: 'json',
          ),
        ),
      );
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting receipt draft: $e');
    }
  }

  static Future<void> deleteWaybillDraft(
    Waybill waybill,
    String draftPath,
  ) async {
    if (draftPath.isEmpty) return;
    try {
      final file = File(
        path.join(
          draftPath,
          'waybills',
          'drafts',
          DocumentNumberService.fileName(
            number: waybill.waybillNumber,
            customerName: waybill.consigneeName,
            extension: 'json',
          ),
        ),
      );
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting waybill draft: $e');
    }
  }

  static Future<void> deleteInvoice(Invoice invoice, String exportPath) async {
    await _deleteFinalizedFiles(
      exportPath: exportPath,
      folder: 'invoices',
      number: invoice.invoiceNumber,
      customerName: invoice.customerName,
    );
  }

  static Future<void> deleteReceipt(Receipt receipt, String exportPath) async {
    await _deleteFinalizedFiles(
      exportPath: exportPath,
      folder: 'receipts',
      number: receipt.receiptNumber,
      customerName: receipt.customerName,
    );
  }

  static Future<void> deleteWaybill(Waybill waybill, String exportPath) async {
    await _deleteFinalizedFiles(
      exportPath: exportPath,
      folder: 'waybills',
      number: waybill.waybillNumber,
      customerName: waybill.consigneeName,
    );
  }

  static Future<void> _deleteFinalizedFiles({
    required String exportPath,
    required String folder,
    required String number,
    required String customerName,
  }) async {
    if (exportPath.isEmpty) return;
    final stem = DocumentNumberService.fileName(
      number: number,
      customerName: customerName,
      extension: '',
    );
    final baseName = stem.endsWith('.')
        ? stem.substring(0, stem.length - 1)
        : stem;
    final jsonFile = File(path.join(exportPath, folder, '$baseName.json'));
    final pdfFiles = [
      File(path.join(exportPath, '$baseName.pdf')),
      File(path.join(exportPath, folder, '$baseName.pdf')),
    ];
    if (await jsonFile.exists()) await jsonFile.delete();
    for (final pdfFile in pdfFiles) {
      if (await pdfFile.exists()) await pdfFile.delete();
    }
  }
}
