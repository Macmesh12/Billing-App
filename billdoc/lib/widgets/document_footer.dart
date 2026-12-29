import 'package:flutter/material.dart';

/// Shared contact footer used by invoice, receipt, and waybill previews.
/// This mirrors the original Django document footer: yellow payment details
/// above a light-gray email and website row.
class DocumentFooter extends StatelessWidget {
  const DocumentFooter({super.key});

  static const _yellow = Color(0xFFEAB308);

  Widget _contactItem(String text, {String? icon}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 18,
              runSpacing: 8,
              children: [
                _contactItem(
                  '0543127562',
                  icon: 'assets/images/mobile_money.png',
                ),
                _contactItem('0505321475', icon: 'assets/images/whatsapp.png'),
                _contactItem('0540673202'),
                const Text(
                  'BANKERS: FIDELITY BANK (2400070371317)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            color: const Color(0xFFD1D5DB),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: const Wrap(
              alignment: WrapAlignment.center,
              spacing: 28,
              runSpacing: 4,
              children: [
                Text(
                  'Email: spaquelsmultimedia@gmail.com',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Website: www.spaquelsmultimedia.org',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF5B21B6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
