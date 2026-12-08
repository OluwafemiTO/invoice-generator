import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../core/core.dart';
import '../models/line_item.dart';
import 'app_button.dart';
import 'form_styles.dart';
import 'labeled_field.dart';

/// One editable line item: description on top, then qty, rate, amount and remove.
class LineItemRow extends StatelessWidget {
  final InvoiceController c;
  final LineItem item;
  final bool first;
  const LineItemRow({super.key, required this.c, required this.item, required this.first});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final it = item;
    final k = '${c.rev}-i${it.id}';
    return Container(
      padding: EdgeInsets.only(top: first ? 0 : 10, bottom: 10),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: p.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            key: ValueKey('$k-d'),
            initial: it.desc,
            hint: 'What the work covers',
            autofocus: c.focusItemId == it.id,
            onChanged: (v) => c.update(() => it.desc = v),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 10,
                child: AppTextField(
                  key: ValueKey('$k-q'),
                  label: 'Qty',
                  initial: numStr(it.qty),
                  type: numberInput,
                  onChanged: (v) => c.update(() => it.qty = parseNum(v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 10,
                child: AppTextField(
                  key: ValueKey('$k-r'),
                  label: 'Rate',
                  initial: numStr(it.rate),
                  type: numberInput,
                  onChanged: (v) => c.update(() => it.rate = parseNum(v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 14,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Text(
                    money(it.amount, c.inv.currency),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sans(14, c: p.text, w: FontWeight.w600, tabular: true),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                '×',
                style: AppButtonStyle.ghost,
                semanticLabel: 'Remove item',
                onPressed: () => c.removeItem(it),
              ),
            ],
          ),
        ],
      ),
    );
  }
}