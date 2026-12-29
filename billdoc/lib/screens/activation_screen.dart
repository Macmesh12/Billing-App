import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

// Change this value before distributing the app.
const appActivationCode = 'SPQ-BILLDOC-2026';

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final _codeController = TextEditingController();
  bool _activatePermanently = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _activate() async {
    if (_codeController.text.trim() != appActivationCode) {
      setState(() => _error = 'Invalid activation code');
      return;
    }
    await context.read<AppState>().activate(permanently: _activatePermanently);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            color: Colors.white,
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 56,
                    color: Color(0xFFEAB308),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Activate BillingDoc',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the activation code to continue using the app.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _codeController,
                    obscureText: true,
                    autofocus: true,
                    onSubmitted: (_) => _activate(),
                    decoration: InputDecoration(
                      labelText: 'Activation code',
                      border: const OutlineInputBorder(),
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: _activatePermanently,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Activate permanently'),
                    subtitle: const Text(
                      'If unchecked, the code will be required next time the app opens.',
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (value) {
                      setState(() => _activatePermanently = value ?? false);
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _activate,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Activate'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
