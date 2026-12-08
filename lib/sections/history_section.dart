import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../core/core.dart';
import '../widgets/fieldset_panel.dart';
import '../widgets/history_row.dart';

/// The list of saved invoices.
class HistorySection extends StatelessWidget {
  final InvoiceController c;
  const HistorySection({super.key, required this.c});

  @override
  Widget build(BuildContext context) => FieldsetPanel(legend: 'Saved invoices', children: [
        if (c.history.isEmpty)
          Text('Invoices you save show up here so you can open them again.',
              style: sans(14, c: context.pal.muted))
        else
          for (var i = 0; i < c.history.length; i++)
            HistoryRow(c: c, invoice: c.history[i], index: i),
      ]);
}