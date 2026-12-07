import 'package:flutter/material.dart';

import 'models.dart';

/// The on-screen invoice. Always white with dark text, in light and dark mode,
/// because it mirrors what the PDF looks like.
class InvoicePaper extends StatelessWidget {
  const InvoicePaper({super.key, required this.inv});

  final Invoice inv;

  static const _ink = Color(0xFF111827);
  static const _muted = Color(0xFF6B7785);
  static const _accent = Color(0xFF0B6E6E);
  static const _line = Color(0xFFE3E8ED);

  TextStyle _s(double size, {FontWeight w = FontWeight.w400, Color c = _ink}) =>
      TextStyle(fontSize: size, fontWeight: w, color: c, height: 1.35);

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          t.toUpperCase(),
          style: _s(10.5, w: FontWeight.w600, c: _muted).copyWith(letterSpacing: 0.8),
        ),
      );

  Widget _lines(List<String> parts) {
    final shown = parts.where((p) => p.isNotEmpty).toList();
    return Text(shown.join('\n'), style: _s(12.5, c: const Color(0xFF374151)));
  }

  Widget _totalRow(String a, String b, {bool strong = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(a, style: _s(strong ? 15 : 12.5, w: strong ? FontWeight.w700 : FontWeight.w400)),
            Text(b, style: _s(strong ? 15 : 12.5, w: strong ? FontWeight.w700 : FontWeight.w400)),
          ],
        ),
      );

  Widget _bankRow(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 92, child: Text(a, style: _s(12.5, c: _muted))),
            Expanded(
              child: Text(b.isEmpty ? '-' : b, style: _s(12.5, w: FontWeight.w600)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cur = inv.currency;
    final rows = inv.items.where((i) => i.desc.isNotEmpty || i.rate != 0).toList();

    return DefaultTextStyle(
      style: _s(12.5),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 8)),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.only(bottom: 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _accent, width: 3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('INVOICE',
                          style: _s(28, w: FontWeight.w700, c: _accent)
                              .copyWith(letterSpacing: 1.2)),
                      Text(inv.number, style: _s(13.5, w: FontWeight.w600)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Issued ${fmtDate(inv.issue)}', style: _s(12)),
                      Text('Due ${fmtDate(inv.due)}', style: _s(12)),
                      Text(cur, style: _s(12, c: _muted)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('From'),
                      Text(inv.from.name, style: _s(14, w: FontWeight.w600)),
                      _lines([inv.from.email, inv.from.phone]),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Billed to'),
                      Text(inv.client.name.isEmpty ? '-' : inv.client.name,
                          style: _s(14, w: FontWeight.w600)),
                      _lines([inv.client.address, inv.client.email]),
                    ],
                  ),
                ),
              ],
            ),
            if (inv.project.isNotEmpty) ...[
              const SizedBox(height: 18),
              _label('Project'),
              Text(inv.project, style: _s(14, w: FontWeight.w600)),
            ],
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFCBD2D9))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [_label('Description'), _label('Amount')],
              ),
            ),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text('Add a line item to see it here.', style: _s(12.5, c: _muted)),
              ),
            for (final i in rows)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: _line)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(i.desc, style: _s(12.5)),
                          Text('${numStr(i.qty)} x ${money(i.rate, cur)}',
                              style: _s(11.5, c: _muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(money(i.amount, cur), style: _s(12.5, w: FontWeight.w600)),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: Column(
                  children: [
                    _totalRow('Subtotal', money(inv.subtotal, cur)),
                    if (inv.depositApplied > 0)
                      _totalRow('Deposit received', '-${money(inv.depositApplied, cur)}'),
                    const Divider(color: _ink, thickness: 1.5, height: 14),
                    _totalRow('Amount due', money(inv.balance, cur), strong: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6F8),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Pay by bank transfer'),
                  _bankRow('Account name', inv.bank.holder),
                  _bankRow('Account no.', inv.bank.number),
                  _bankRow('Bank', inv.bank.bank),
                  _bankRow('Reference', inv.number),
                ],
              ),
            ),
            if (inv.notes.isNotEmpty) ...[
              const SizedBox(height: 16),
              _label('Notes'),
              Text(inv.notes, style: _s(12.5, c: const Color(0xFF374151))),
            ],
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: _line)),
              ),
              child: Text('Thank you for your business.', style: _s(11.5, c: _muted)),
            ),
          ],
        ),
      ),
    );
  }
}
