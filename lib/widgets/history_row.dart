import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../core/core.dart';
import '../models/invoice.dart';
import 'app_button.dart';

/// One saved invoice in the history list, with Open and delete buttons.
class HistoryRow extends StatelessWidget {
  final InvoiceController c;
  final Invoice invoice;
  final int index;
  const HistoryRow({super.key, required this.c, required this.invoice, required this.index});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final h = invoice;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: index == 0 ? null : Border(top: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: h.number,
                      style: sans(14, c: p.text, w: FontWeight.w700, tabular: true),
                    ),
                    TextSpan(
                      text: ' ${h.client.name.isEmpty ? 'No client' : h.client.name}',
                      style: sans(14, c: p.text),
                    ),
                  ]),
                ),
                Text(
                  '${fmtDate(h.issue)} · ${money(h.balance, h.currency)}',
                  style: sans(12, c: p.muted, tabular: true),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppButton('Open', onPressed: () => c.openInvoice(index)),
          const SizedBox(width: 8),
          AppButton(
            '×',
            style: AppButtonStyle.ghost,
            semanticLabel: 'Delete ${h.number}',
            onPressed: () => c.deleteInvoice(index),
          ),
        ],
      ),
    );
  }
}