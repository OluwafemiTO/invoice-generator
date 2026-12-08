import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'models.dart';
import 'theme.dart';

/// The on-screen invoice sheet. Same layout as the HTML version, and always
/// white with dark text in light and dark mode, because it mirrors the PDF.
class InvoicePaper extends StatelessWidget {
  const InvoicePaper({super.key, required this.inv});

  final Invoice inv;

  static const _ink = Color(0xFF111827);
  static const _muted = Color(0xFF6B7785);
  static const _accent = Color(0xFF0B6E6E);
  static const _text = Color(0xFF374151);
  static const _rule = Color(0xFFE8ECF0);
  static const _headRule = Color(0xFFD1D7DE);

  TextStyle _s(
    double size, {
    FontWeight w = FontWeight.w400,
    Color c = _ink,
    double? ls,
    bool tab = false,
  }) =>
      bodyStyle(c, size: size, weight: w, letterSpacing: ls, tabular: tab);

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(t.toUpperCase(), style: _s(11, w: FontWeight.w600, c: _muted, ls: 0.88)),
      );

  Widget _two(bool narrow, Widget a, Widget b) => narrow
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [a, const SizedBox(height: 20), b],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Expanded(child: a), const SizedBox(width: 20), Expanded(child: b)],
        );

  String _join(List<String> parts) => parts.where((p) => p.isNotEmpty).join('\n');

  Widget _totalLine(String a, String b) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(a, style: _s(13, tab: true)),
          Text(b, style: _s(13, tab: true)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final cur = inv.currency;
    final vw = MediaQuery.of(context).size.width;
    final narrow = vw <= 560;
    final pad = (vw * 0.04).clamp(20.0, 44.0);
    final rows = inv.items.where((i) => i.desc.isNotEmpty || i.rate != 0).toList();

    Widget head() => Container(
          width: double.infinity,
          padding: const EdgeInsets.only(bottom: 18),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: _accent, width: 3)),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            runSpacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'INVOICE',
                    style: headStyle(_accent, size: 30, height: 1, letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 6),
                  Text(inv.number, style: _s(14, w: FontWeight.w600, tab: true)),
                ],
              ),
              Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                children: [
                  for (final e in [
                    ['Issued', fmtDate(inv.issue)],
                    ['Due', fmtDate(inv.due)],
                    ['Currency', cur],
                  ])
                    TableRow(children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 14, top: 1, bottom: 1),
                        child: Text(e[0], style: _s(12, c: _muted)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(e[1], style: _s(12, w: FontWeight.w500, tab: true)),
                        ),
                      ),
                    ]),
                ],
              ),
            ],
          ),
        );

    Widget party(String label, String name, String lines) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label),
            Text(name, style: _s(14, w: FontWeight.w600)),
            if (lines.isNotEmpty) Text(lines, style: _s(13, c: _text)),
          ],
        );

    Widget cell(String s, {bool right = false, bool header = false}) {
      final style = header
          ? _s(11, w: FontWeight.w600, c: _muted, ls: 0.66)
          : _s(13, tab: true);
      final text = Text(header ? s.toUpperCase() : s, style: style, softWrap: !right);
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: header ? 8 : 10),
        child: right ? Align(alignment: Alignment.centerRight, child: text) : text,
      );
    }

    Widget items() => LayoutBuilder(builder: (context, c) {
          final w = math.max(440.0, c.maxWidth);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: w,
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(),
                  1: IntrinsicColumnWidth(),
                  2: IntrinsicColumnWidth(),
                  3: IntrinsicColumnWidth(),
                },
                children: [
                  TableRow(
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: _headRule)),
                    ),
                    children: [
                      cell('Description', header: true),
                      cell('Qty', header: true, right: true),
                      cell('Rate', header: true, right: true),
                      cell('Amount', header: true, right: true),
                    ],
                  ),
                  if (rows.isEmpty)
                    TableRow(
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: _rule)),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                          child: Text('Add a line item to see it here.',
                              style: _s(13, c: _muted)),
                        ),
                        const SizedBox.shrink(),
                        const SizedBox.shrink(),
                        const SizedBox.shrink(),
                      ],
                    ),
                  for (final i in rows)
                    TableRow(
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: _rule)),
                      ),
                      children: [
                        cell(i.desc),
                        cell(numStr(i.qty), right: true),
                        cell(money(i.rate, cur), right: true),
                        cell(money(i.amount, cur), right: true),
                      ],
                    ),
                ],
              ),
            ),
          );
        });

    Widget totals() => LayoutBuilder(builder: (context, c) {
          return Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: math.min(320.0, c.maxWidth),
              child: Column(
                children: [
                  _totalLine('Subtotal', money(inv.subtotal, cur)),
                  if (inv.depositApplied > 0) ...[
                    const SizedBox(height: 6),
                    _totalLine('Deposit received', '-${money(inv.depositApplied, cur)}'),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.only(top: 8),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: _ink, width: 2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Amount due', style: headStyle(_ink, size: 16, height: 1.3, tabular: true)),
                        Text(money(inv.balance, cur),
                            style: headStyle(_ink, size: 16, height: 1.3, tabular: true)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        });

    Widget bankBox() => Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F6F8),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Pay by bank transfer'),
              Table(
                columnWidths: const {
                  0: IntrinsicColumnWidth(),
                  1: FlexColumnWidth(),
                },
                children: [
                  for (final e in [
                    ['Account name', inv.bank.holder.isEmpty ? '-' : inv.bank.holder],
                    ['Account no.', inv.bank.number.isEmpty ? '-' : inv.bank.number],
                    ['Bank', inv.bank.bank.isEmpty ? '-' : inv.bank.bank],
                    ['Reference', inv.number],
                  ])
                    TableRow(children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 12, top: 1.5, bottom: 1.5),
                        child: Text(e[0], style: _s(13, c: _muted)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1.5),
                        child: Text(e[1], style: _s(13, w: FontWeight.w600, tab: true)),
                      ),
                    ]),
                ],
              ),
            ],
          ),
        );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(color: Color(0x1F000000), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(color: Color(0x1A000000), blurRadius: 32, offset: Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          head(),
          const SizedBox(height: 22),
          _two(
            narrow,
            party('From', inv.from.name, _join([inv.from.email, inv.from.phone])),
            party('Billed to', inv.client.name, _join([inv.client.address, inv.client.email])),
          ),
          if (inv.project.isNotEmpty) ...[
            const SizedBox(height: 20),
            _label('Project'),
            Text(inv.project, style: _s(14, w: FontWeight.w600)),
          ],
          const SizedBox(height: 10),
          items(),
          const SizedBox(height: 14),
          totals(),
          const SizedBox(height: 26),
          _two(
            narrow,
            bankBox(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Notes'),
                if (inv.notes.isNotEmpty) Text(inv.notes, style: _s(13, c: _text)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: _rule)),
            ),
            child: Text('Thank you for your business.', style: _s(12, c: _muted)),
          ),
        ],
      ),
    );
  }
}
