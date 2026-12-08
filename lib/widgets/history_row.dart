import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../core/core.dart';
import '../models/invoice_summary.dart';
import 'app_button.dart';

/// One saved invoice in the history list.
class HistoryRow extends StatelessWidget {
  final InvoiceController c;
  final InvoiceSummary invoice;
  final int index;
  const HistoryRow({super.key, required this.c, required this.invoice, required this.index});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final h = invoice;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: index == 0 ? null : Border(top: BorderSide(color: p.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: h.number,
                      style: sans(14, c: p.text, w: FontWeight.w700, tabular: true),
                    ),
                    TextSpan(
                      text: ' ${h.clientName.isEmpty ? 'No client' : h.clientName}',
                      style: sans(14, c: p.text),
                    ),
                  ]),
                ),
              ),
              AppButton(
                '×',
                style: AppButtonStyle.ghost,
                semanticLabel: 'Delete ${h.number}',
                onPressed: () => c.deleteInvoice(index),
              ),
            ],
          ),
          Text(
            '${fmtDate(h.issue)} · ${money(h.balance, h.currency)} · ${h.statusLabel}',
            style: sans(12, c: h.isPaid ? p.accent : p.muted, tabular: true),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton('Open', onPressed: () => c.openInvoice(index)),
              AppButton(
                h.isPaid ? 'Mark unpaid' : 'Mark paid',
                style: AppButtonStyle.ghost,
                onPressed: () => c.togglePaid(index),
              ),
            ],
          ),
        ],
      ),
    );
  }
}