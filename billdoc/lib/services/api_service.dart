import 'document_number_service.dart';

/// Compatibility facade for the local document-numbering service.
class ApiService {
  static Future<String> getNextInvoiceNumber({
    String billingPath = '',
    String draftPath = '',
  }) {
    return DocumentNumberService.nextNumber(
      type: DocumentType.invoice,
      billingPath: billingPath,
      draftPath: draftPath,
    );
  }

  static Future<String> getNextReceiptNumber({
    String billingPath = '',
    String draftPath = '',
  }) {
    return DocumentNumberService.nextNumber(
      type: DocumentType.receipt,
      billingPath: billingPath,
      draftPath: draftPath,
    );
  }

  static Future<String> getNextWaybillNumber({
    String billingPath = '',
    String draftPath = '',
  }) {
    return DocumentNumberService.nextNumber(
      type: DocumentType.waybill,
      billingPath: billingPath,
      draftPath: draftPath,
    );
  }

  static Future<String> getNextSalesQuotationNumber({
    String billingPath = '',
    String draftPath = '',
  }) {
    return DocumentNumberService.nextNumber(
      type: DocumentType.salesQuotation,
      billingPath: billingPath,
      draftPath: draftPath,
    );
  }
}
