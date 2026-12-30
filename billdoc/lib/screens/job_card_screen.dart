import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import '../models/job_card.dart';
import '../providers/app_state.dart';
import '../services/document_number_service.dart';
import '../services/job_card_service.dart';
import '../services/pdf_service.dart';
import '../services/share_service.dart';

const _jobTypes = [
  'PAPER. W',
  'CARD. W',
  'LARGE F P.',
  'DTF / UV',
  'PLOTTING',
  'EMBROIDERY',
  'LAMINATION',
  'SOUVENIRS',
  'SAV',
  'T SAV',
  'FLEXY',
  'SCOTCH',
  'VINNYL',
  'PRINTABLE VINNYL',
  'BOND PAPER',
  'MATT / ART PAPER',
  'MATT / ART CARD',
  'SPECIAL MAT.',
  'CREATIVES',
  'CUTTING',
  'WEB/APP',
  'BRANDING',
  'Print & Cut',
  'Hand Cut',
];

class JobCardScreen extends StatefulWidget {
  const JobCardScreen({super.key});

  @override
  State<JobCardScreen> createState() => _JobCardScreenState();
}

class _JobCardScreenState extends State<JobCardScreen> {
  JobCard _jobCard = JobCard(date: _today());
  List<String> _recentTypes = [];
  bool _preview = false;
  bool _saved = false;

  static String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _loadOrderNumber();
    _loadRecentTypes();
  }

  Future<void> _loadOrderNumber() async {
    final number = await JobCardService.nextOrderNumberPreview();
    if (mounted) {
      setState(() => _jobCard = _jobCard.copyWith(orderNumber: number));
    }
  }

  Future<void> _loadRecentTypes() async {
    final recent = await JobCardService.recentWorkTypes();
    if (mounted) setState(() => _recentTypes = recent);
  }

  List<String> get _orderedTypes => [
    ..._recentTypes,
    ..._jobTypes.where((type) => !_recentTypes.contains(type)),
  ];

  Future<void> _selectWorkType(String? type) async {
    if (type == null) return;
    final types = List<String>.from(_jobCard.workTypes);
    if (!types.contains(type)) types.add(type);
    await JobCardService.rememberWorkType(type);
    final recent = await JobCardService.recentWorkTypes();
    if (mounted) {
      setState(() {
        _jobCard = _jobCard.copyWith(workTypes: types);
        _recentTypes = recent;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text(_preview ? 'Job Card Preview' : 'Create Job Card'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => appState.setActiveView('home'),
        ),
        actions: [
          if (_preview) ...[
            if (!_saved)
              TextButton.icon(
                onPressed: _saveJobCard,
                icon: const Icon(Icons.save),
                label: const Text('Save'),
              ),
            IconButton(
              tooltip: 'Share to WhatsApp',
              icon: const Icon(Icons.share),
              onPressed: _saved ? _shareJobCard : _saveFirstMessage,
            ),
            IconButton(
              tooltip: 'Export PDF',
              icon: const Icon(Icons.print),
              onPressed: _saved ? () => _exportPdf(context) : _saveFirstMessage,
            ),
            TextButton.icon(
              onPressed: () => setState(() => _preview = false),
              icon: const Icon(Icons.edit),
              label: const Text('Edit'),
            ),
          ] else
            TextButton.icon(
              onPressed: () => setState(() => _preview = true),
              icon: const Icon(Icons.visibility),
              label: const Text('Preview'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: _preview ? _buildPreview() : _buildEditor(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ORDER NUMBER ${_jobCard.orderNumber}',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Color(0xFF172033),
          ),
        ),
        const Divider(thickness: 3),
        Row(
          children: [
            Expanded(
              child: _field(
                'Date',
                _jobCard.date,
                (v) => setState(() => _jobCard = _jobCard.copyWith(date: v)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _readOnlyField('Order Number', _jobCard.orderNumber),
            ),
          ],
        ),
        _buildClientDropdown(),
        _field(
          'Work file',
          _jobCard.workFile,
          (v) => setState(() => _jobCard = _jobCard.copyWith(workFile: v)),
        ),
        const SizedBox(height: 12),
        const Text(
          'Type of work',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Add type of work',
            helperText: 'Recently used types appear first',
            border: OutlineInputBorder(),
          ),
          items: _orderedTypes
              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
              .toList(),
          onChanged: _selectWorkType,
        ),
        if (_jobCard.workTypes.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _jobCard.workTypes
                .map(
                  (type) => InputChip(
                    label: Text(type),
                    onDeleted: () {
                      final types = List<String>.from(_jobCard.workTypes)
                        ..remove(type);
                      setState(
                        () => _jobCard = _jobCard.copyWith(workTypes: types),
                      );
                    },
                  ),
                )
                .toList(),
          ),
        ],
        _field(
          'Detailed description',
          _jobCard.detailedDescription,
          (v) => setState(
            () => _jobCard = _jobCard.copyWith(detailedDescription: v),
          ),
          maxLines: 5,
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => setState(() => _preview = true),
          icon: const Icon(Icons.visibility),
          label: const Text('Preview Job Card'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _saveJobCard,
          icon: const Icon(Icons.save),
          label: const Text('Save Job Card'),
        ),
      ],
    );
  }

  Widget _buildPreview() {
    return AspectRatio(
      aspectRatio: 600 / 400,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 600,
          height: 400,
          child: _jobCardPanel(_jobCard, large: true),
        ),
      ),
    );
  }

  Widget _buildClientDropdown() {
    final customers = context.read<AppState>().settings.customers;
    if (customers.isEmpty) {
      return _field(
        'Client account / name',
        _jobCard.clientName,
        (v) => setState(() => _jobCard = _jobCard.copyWith(clientName: v)),
      );
    }
    final selected =
        customers.any((customer) => customer.name == _jobCard.clientName)
        ? _jobCard.clientName
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: selected,
        decoration: const InputDecoration(
          labelText: 'Client account / name',
          border: OutlineInputBorder(),
        ),
        hint: const Text('Select a contact'),
        items: customers
            .map(
              (customer) => DropdownMenuItem(
                value: customer.name,
                child: Text(customer.name),
              ),
            )
            .toList(),
        onChanged: (name) {
          if (name != null) {
            setState(() => _jobCard = _jobCard.copyWith(clientName: name));
          }
        },
      ),
    );
  }

  Widget _jobCardPanel(JobCard card, {bool large = false}) {
    return Container(
      padding: EdgeInsets.all(large ? 18 : 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFCBD5E1),
          width: large ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(large ? 10 : 5),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: large ? 10 : 4),
            decoration: BoxDecoration(
              color: const Color(0xFFEAB308),
              borderRadius: BorderRadius.circular(large ? 6 : 3),
            ),
            child: Text(
              'ORDER NUMBER ${card.orderNumber}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: large ? 32 : 12,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
          ),
          Divider(thickness: large ? 3 : 1),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Date: ${card.date}',
                style: TextStyle(
                  fontSize: large ? 14 : 6,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Order No.: ${card.orderNumber}',
                style: TextStyle(
                  fontSize: large ? 14 : 6,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          _previewLine('CLIENT ACNT.', card.clientName, large),
          _previewLine('WORK FILE', card.workFile, large),
          const SizedBox(height: 6),
          Wrap(
            spacing: large ? 10 : 4,
            runSpacing: 5,
            children: card.workTypes
                .map(
                  (type) => Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: large ? 10 : 4,
                      vertical: large ? 6 : 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4C2),
                      borderRadius: BorderRadius.circular(large ? 14 : 4),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(fontSize: large ? 10 : 5),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: large ? 150 : 45,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
            child: Text(
              'DETAILED DESCRIPTION:\n${card.detailedDescription}',
              style: TextStyle(
                fontSize: large ? 11 : 5,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewLine(String label, String value, bool large) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(large ? 7 : 3),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Text('$label: $value', style: TextStyle(fontSize: large ? 13 : 6)),
    );
  }

  Widget _field(
    String label,
    String value,
    ValueChanged<String> onChanged, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: value,
        maxLines: maxLines,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _readOnlyField(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      initialValue: value,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  Future<void> _exportPdf(BuildContext context) async {
    final settings = context.read<AppState>().settings;
    if (settings.pdfExportPath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set PDF export path in Settings')),
      );
      return;
    }
    final bytes = await PdfService.generateJobCardPdfData(_jobCard);
    final directory = Directory(path.join(settings.pdfExportPath, 'job_cards'));
    await directory.create(recursive: true);
    final filename = DocumentNumberService.fileName(
      number: 'JOBCARD-${_jobCard.date}-${_jobCard.orderNumber}',
      customerName: _jobCard.clientName,
      extension: 'pdf',
    );
    await File(path.join(directory.path, filename)).writeAsBytes(bytes);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Job card PDF exported')));
    }
  }

  Future<void> _saveJobCard() async {
    if (_saved) return;
    final number = await JobCardService.reserveNextOrderNumber();
    if (!mounted) return;
    setState(() {
      _jobCard = _jobCard.copyWith(orderNumber: number);
      _saved = true;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Job card $number saved')));
  }

  void _saveFirstMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Save the job card before sharing or exporting it'),
      ),
    );
  }

  Future<void> _shareJobCard() async {
    final customers = context.read<AppState>().settings.customers;
    final matches = customers.where((item) => item.name == _jobCard.clientName);
    final pdfBytes = await PdfService.generateJobCardPdfData(_jobCard);
    await ShareService.showWhatsAppShare(
      context,
      recipientPhone: matches.isEmpty ? '' : matches.first.phone,
      pdfBytes: pdfBytes,
      fileName: DocumentNumberService.fileName(
        number: 'JOBCARD-${_jobCard.date}-${_jobCard.orderNumber}',
        customerName: _jobCard.clientName,
        extension: 'pdf',
      ),
    );
  }
}
