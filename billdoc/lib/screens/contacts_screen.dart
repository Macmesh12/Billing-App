import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/customer.dart';
import '../providers/app_state.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final customers = appState.settings.customers;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => appState.setActiveView('home'),
        ),
        actions: [
          TextButton.icon(
            onPressed: _showWhatsAppSyncInfo,
            icon: const Icon(Icons.sync),
            label: const Text('WhatsApp Sync'),
          ),
          TextButton.icon(
            onPressed: () => _importCsv(appState),
            icon: const Icon(Icons.upload_file),
            label: const Text('Import CSV'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${customers.length} contacts',
                      style: const TextStyle(fontSize: 18),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _editContact(appState),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Contact'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: customers.isEmpty
                      ? const Center(child: Text('No contacts yet'))
                      : ListView.builder(
                          itemCount: customers.length,
                          itemBuilder: (context, index) {
                            final customer = customers[index];
                            return Card(
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFEAB308),
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.white,
                                  ),
                                ),
                                title: Text(customer.name),
                                subtitle: Text(
                                  [
                                    if (customer.phone.isNotEmpty)
                                      customer.phone,
                                    if (customer.email.isNotEmpty)
                                      customer.email,
                                  ].join(' • '),
                                ),
                                trailing: Wrap(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () =>
                                          _editContact(appState, customer),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          appState.deleteCustomer(customer.id),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _editContact(AppState appState, [Customer? customer]) async {
    final name = TextEditingController(text: customer?.name ?? '');
    final phone = TextEditingController(text: customer?.phone ?? '');
    final email = TextEditingController(text: customer?.email ?? '');
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(customer == null ? 'Add Contact' : 'Edit Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Client name'),
            ),
            TextField(
              controller: phone,
              decoration: const InputDecoration(labelText: 'Phone / WhatsApp'),
            ),
            TextField(
              controller: email,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final updated = (customer ?? Customer()).copyWith(
                name: name.text.trim(),
                phone: phone.text.trim(),
                email: email.text.trim(),
              );
              if (customer == null) {
                appState.addCustomer(updated);
              } else {
                appState.updateCustomer(updated);
              }
              Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == true && mounted) setState(() {});
  }

  Future<void> _importCsv(AppState appState) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
      withData: true,
    );
    final bytes = result?.files.single.bytes;
    if (bytes == null) return;
    var imported = 0;
    for (final line in utf8.decode(bytes).split(RegExp(r'\r?\n'))) {
      if (line.trim().isEmpty) continue;
      final fields = line.split(',').map((field) => field.trim()).toList();
      if (fields.first.toLowerCase() == 'name') continue;
      if (fields.first.isEmpty) continue;
      appState.addCustomer(
        Customer(
          name: fields[0],
          email: fields.length > 1 ? fields[1] : '',
          phone: fields.length > 2 ? fields[2] : '',
        ),
      );
      imported++;
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$imported contacts imported')));
    }
  }

  void _showWhatsAppSyncInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('WhatsApp contacts'),
        content: const Text(
          'The regular WhatsApp app does not expose its contacts to other apps, '
          'so BillingDoc cannot automatically read new WhatsApp contacts. '
          'You can import an exported CSV here. Automatic syncing is possible '
          'only through WhatsApp Business Cloud API with a business phone '
          'number, access token, and webhook configuration.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
