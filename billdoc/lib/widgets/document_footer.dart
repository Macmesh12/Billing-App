import 'package:flutter/material.dart';

/// Shared payment footer used by invoice, receipt, and waybill previews.
class DocumentFooter extends StatelessWidget {
  const DocumentFooter({super.key});

  static const _yellow = Color(0xFFEAB308);

  Widget _contactItem(String label, String text, {String? icon}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: $text',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        if (icon != null) ...[
          const SizedBox(width: 5),
          Image.asset(icon, width: 20, height: 20, fit: BoxFit.contain),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 2)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: _yellow,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 24,
              runSpacing: 8,
              children: [
                _contactItem(
                  'MoMo',
                  '0543127562',
                  icon: 'assets/images/mobile_money.png',
                ),
                _contactItem('Bank', 'Fidelity Bank (2400070371317)'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
