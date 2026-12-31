import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import '../models/invoice.dart';
import '../models/receipt.dart';
import '../models/waybill.dart';
import '../models/settings.dart';
import '../models/customer.dart';
import '../services/storage_service.dart';
import '../services/pdf_service.dart';
import '../services/document_number_service.dart';

class AppState with ChangeNotifier {
  String _activeView = 'home';
  String _activeTab = 'invoices';
  Invoice _invoiceData = Invoice();
  Receipt _receiptData = Receipt();
  Waybill _waybillData = Waybill();
  AppSettings _settings = AppSettings();
  bool _setupComplete = false;
  bool _activated = false;
  int _documentSession = 0;

  // Lists for recent and draft items
  List<Invoice> _recentInvoices = [];
  List<Invoice> _draftInvoices = [];
  List<Receipt> _recentReceipts = [];
  List<Receipt> _draftReceipts = [];
  List<Waybill> _recentWaybills = [];
  List<Waybill> _draftWaybills = [];

  AppState() {
    _loadSettings();
  }

  String get activeView => _activeView;
  String get activeTab => _activeTab;
  Invoice get invoiceData => _invoiceData;
  Receipt get receiptData => _receiptData;
  Waybill get waybillData => _waybillData;
  AppSettings get settings => _settings;
  bool get setupComplete => _setupComplete;
  bool get activated => _activated;
  int get documentSession => _documentSession;

  List<Invoice> get recentInvoices => _recentInvoices;
  List<Invoice> get draftInvoices => _draftInvoices;
  List<Receipt> get recentReceipts => _recentReceipts;
  List<Receipt> get draftReceipts => _draftReceipts;
  List<Waybill> get recentWaybills => _recentWaybills;
  List<Waybill> get draftWaybills => _draftWaybills;

  void setActiveView(String view) {
    _activeView = view;
    notifyListeners();
  }

  Future<void> startNewDocument(String view) async {
    final today = DateTime.now().toString().split(' ').first;
    switch (view) {
      case 'invoice':
        _invoiceData = Invoice();
        break;
      case 'receipt':
        _receiptData = Receipt();
        break;
      case 'waybill':
        _waybillData = Waybill();
        break;
    }

    try {
      final number = await DocumentNumberService.nextNumber(
        type: switch (view) {
          'invoice' => DocumentType.invoice,
          'receipt' => DocumentType.receipt,
          'waybill' => DocumentType.waybill,
          _ => throw ArgumentError('Unsupported document type: $view'),
        },
        billingPath: _settings.pdfExportPath,
        draftPath: _settings.draftSavePath,
      );
      switch (view) {
        case 'invoice':
          _invoiceData = _invoiceData.copyWith(
            invoiceNumber: number,
            date: today,
          );
          break;
        case 'receipt':
          _receiptData = _receiptData.copyWith(
            receiptNumber: number,
            date: today,
          );
          break;
        case 'waybill':
          _waybillData = _waybillData.copyWith(
            waybillNumber: number,
            date: today,
          );
          break;
      }
    } catch (_) {
      // The document screen has its own retry path. Still open it with the
      // current PC date if storage cannot be scanned at this moment.
      switch (view) {
        case 'invoice':
          _invoiceData = _invoiceData.copyWith(date: today);
          break;
        case 'receipt':
          _receiptData = _receiptData.copyWith(date: today);
          break;
        case 'waybill':
          _waybillData = _waybillData.copyWith(date: today);
          break;
      }
    }
    _documentSession++;
    _activeView = view;
    notifyListeners();
  }

  /// Opens an existing or already prepared document in a fresh screen
  /// session without replacing its data.
  void beginDocumentSession(String view) {
    _documentSession++;
    _activeView = view;
    notifyListeners();
  }

  void setActiveTab(String tab) {
    _activeTab = tab;
    notifyListeners();
  }

  void updateInvoiceData(Invoice data) {
    _invoiceData = data;
    notifyListeners();
  }

  void updateReceiptData(Receipt data) {
    _receiptData = data;
    notifyListeners();
  }

  void updateWaybillData(Waybill data) {
    _waybillData = data;
    notifyListeners();
  }

  void updateSettings(AppSettings settings) {
    _settings = settings;
    _saveSettings();
    loadAllDocuments();
    notifyListeners();
  }

  // Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _activated = prefs.getBool('app_activation_permanent') ?? false;
      _setupComplete = prefs.getBool('app_setup_complete') ?? false;
      final settingsJson = prefs.getString('app_settings');
      if (settingsJson != null) {
        final Map<String, dynamic> json = jsonDecode(settingsJson);
        _settings = AppSettings.fromJson(json);
        notifyListeners();
      }
      await _ensureStoragePaths();
      await loadAllDocuments();
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  /// Supplies reliable per-user storage when the setup screen is skipped.
  ///
  /// This is especially important on Windows, where writing beside the
  /// installed executable may require administrator permissions. The paths
  /// selected by the user are always preserved.
  Future<void> _ensureStoragePaths() async {
    if (kIsWeb ||
        (_settings.draftSavePath.isNotEmpty &&
            _settings.pdfExportPath.isNotEmpty)) {
      return;
    }

    final appDirectory = await getApplicationSupportDirectory();
    final root = path.join(appDirectory.path, 'BillDoc');
    final updated = _settings.copyWith(
      draftSavePath: _settings.draftSavePath.isEmpty
          ? path.join(root, 'drafts')
          : _settings.draftSavePath,
      pdfExportPath: _settings.pdfExportPath.isEmpty
          ? path.join(root, 'exports')
          : _settings.pdfExportPath,
    );

    _settings = updated;
    await _saveSettings();
    notifyListeners();
  }

  // Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = jsonEncode(_settings.toJson());
      await prefs.setString('app_settings', settingsJson);
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  Future<void> _loadInvoicesFromStorage() async {
    try {
      // Load drafts and finalized invoices from shared paths if configured
      _draftInvoices = await StorageService.loadInvoiceDrafts(
        _settings.draftSavePath,
      );
      _recentInvoices = await StorageService.loadRecentInvoices(
        _settings.pdfExportPath,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading invoices from storage: $e');
    }
  }

  // Save invoice as draft
  Future<void> saveInvoiceAsDraft(Invoice invoice) async {
    await StorageService.saveInvoiceDraft(invoice, _settings.draftSavePath);
    await _loadInvoicesFromStorage();
  }

  // Save invoice to recents (finalized)
  Future<void> saveInvoiceToRecents(Invoice invoice) async {
    await StorageService.saveInvoiceToRecents(invoice, _settings.pdfExportPath);
    await PdfService.generateAndSave(
      invoice,
      directory: _settings.pdfExportPath,
    );
    await loadAllDocuments();
  }

  // Save receipt as draft
  Future<void> saveReceiptAsDraft(Receipt receipt) async {
    await StorageService.saveReceiptDraft(receipt, _settings.draftSavePath);
    _draftReceipts.removeWhere((r) => r.receiptNumber == receipt.receiptNumber);
    _draftReceipts.insert(0, receipt);
    if (_draftReceipts.length > 50) {
      _draftReceipts = _draftReceipts.sublist(0, 50);
    }
    notifyListeners();
  }

  // Save receipt to recents
  Future<void> saveReceiptToRecents(Receipt receipt) async {
    await StorageService.saveReceiptToRecents(receipt, _settings.pdfExportPath);
    _draftReceipts.removeWhere((r) => r.receiptNumber == receipt.receiptNumber);
    _recentReceipts.removeWhere(
      (r) => r.receiptNumber == receipt.receiptNumber,
    );
    _recentReceipts.insert(0, receipt);
    if (_recentReceipts.length > 100) {
      _recentReceipts = _recentReceipts.sublist(0, 100);
    }
    notifyListeners();
  }

  // Save waybill as draft
  Future<void> saveWaybillAsDraft(Waybill waybill) async {
    await StorageService.saveWaybillDraft(waybill, _settings.draftSavePath);
    _draftWaybills.removeWhere((w) => w.waybillNumber == waybill.waybillNumber);
    _draftWaybills.insert(0, waybill);
    if (_draftWaybills.length > 50) {
      _draftWaybills = _draftWaybills.sublist(0, 50);
    }
    notifyListeners();
  }

  // Save waybill to recents
  Future<void> saveWaybillToRecents(Waybill waybill) async {
    await StorageService.saveWaybillToRecents(waybill, _settings.pdfExportPath);
    _draftWaybills.removeWhere((w) => w.waybillNumber == waybill.waybillNumber);
    _recentWaybills.removeWhere(
      (w) => w.waybillNumber == waybill.waybillNumber,
    );
    _recentWaybills.insert(0, waybill);
    if (_recentWaybills.length > 100) {
      _recentWaybills = _recentWaybills.sublist(0, 100);
    }
    notifyListeners();
  }

  // Delete from drafts
  Future<void> deleteInvoiceDraft(Invoice invoice) async {
    await StorageService.deleteInvoiceDraft(invoice, _settings.draftSavePath);
    await _loadInvoicesFromStorage();
  }

  Future<void> deleteReceiptDraft(Receipt receipt) async {
    await StorageService.deleteReceiptDraft(receipt, _settings.draftSavePath);
    _draftReceipts.removeWhere((r) => r.receiptNumber == receipt.receiptNumber);
    notifyListeners();
  }

  Future<void> deleteWaybillDraft(Waybill waybill) async {
    await StorageService.deleteWaybillDraft(waybill, _settings.draftSavePath);
    _draftWaybills.removeWhere((w) => w.waybillNumber == waybill.waybillNumber);
    notifyListeners();
  }

  Future<void> deleteInvoice(Invoice invoice) async {
    await StorageService.deleteInvoice(invoice, _settings.pdfExportPath);
    _recentInvoices.removeWhere(
      (item) => item.invoiceNumber == invoice.invoiceNumber,
    );
    notifyListeners();
  }

  Future<void> deleteReceipt(Receipt receipt) async {
    await StorageService.deleteReceipt(receipt, _settings.pdfExportPath);
    _recentReceipts.removeWhere(
      (item) => item.receiptNumber == receipt.receiptNumber,
    );
    notifyListeners();
  }

  Future<void> deleteWaybill(Waybill waybill) async {
    await StorageService.deleteWaybill(waybill, _settings.pdfExportPath);
    _recentWaybills.removeWhere(
      (item) => item.waybillNumber == waybill.waybillNumber,
    );
    notifyListeners();
  }

  // Customer management
  void addCustomer(Customer customer) {
    final customers = List<Customer>.from(_settings.customers);
    customers.add(customer);
    _settings = _settings.copyWith(customers: customers);
    _saveSettings();
    notifyListeners();
  }

  void updateCustomer(Customer customer) {
    final customers = List<Customer>.from(_settings.customers);
    final index = customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      customers[index] = customer;
      _settings = _settings.copyWith(customers: customers);
      _saveSettings();
      notifyListeners();
    }
  }

  void deleteCustomer(String customerId) {
    final customers = List<Customer>.from(_settings.customers);
    customers.removeWhere((c) => c.id == customerId);
    _settings = _settings.copyWith(customers: customers);
    _saveSettings();
    notifyListeners();
  }

  void completeSetup() {
    _setupComplete = true;
    SharedPreferences.getInstance().then(
      (prefs) => prefs.setBool('app_setup_complete', true),
    );
    notifyListeners();
    // Load documents from file system after setup
    loadAllDocuments();
  }

  Future<void> activate({required bool permanently}) async {
    _activated = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('app_activation_permanent', permanently);
    notifyListeners();
  }

  // Load all documents from file system
  Future<void> loadAllDocuments() async {
    if (_settings.draftSavePath.isEmpty && _settings.pdfExportPath.isEmpty) {
      return;
    }

    try {
      // Load drafts
      _draftInvoices = await StorageService.loadInvoiceDrafts(
        _settings.draftSavePath,
      );
      _draftReceipts = await StorageService.loadReceiptDrafts(
        _settings.draftSavePath,
      );
      _draftWaybills = await StorageService.loadWaybillDrafts(
        _settings.draftSavePath,
      );

      // Load recents
      _recentInvoices = await StorageService.loadRecentInvoices(
        _settings.pdfExportPath,
      );
      _recentReceipts = await StorageService.loadRecentReceipts(
        _settings.pdfExportPath,
      );
      _recentWaybills = await StorageService.loadRecentWaybills(
        _settings.pdfExportPath,
      );

      notifyListeners();
    } catch (e) {
      print('Error loading documents: $e');
    }
  }

  // Refresh documents (call this when paths change)
  Future<void> refreshDocuments() async {
    await loadAllDocuments();
  }
}
