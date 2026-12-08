import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../core/core.dart';
import '../widgets/app_button.dart';
import '../widgets/fieldset_panel.dart';
import '../widgets/form_styles.dart';
import '../widgets/labeled_field.dart';
import '../widgets/line_item_row.dart';

/// The line items, the Add item button and the deposit.
class ItemsSection extends StatelessWidget {
  final InvoiceController c;
  const ItemsSection({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final inv = c.inv;
    return FieldsetPanel(legend: 'Line items', children: [
      for (var i = 0; i < inv.items.length; i++)
        LineItemRow(c: c, item: inv.items[i], first: i == 0),
      const SizedBox(height: 10),
      Align(
        alignment: Alignment.centerLeft,
        child: AppButton('Add item', onPressed: c.addItem),
      ),
      const SizedBox(height: 12),
      AppTextField(
        key: ValueKey('${c.rev}-deposit'),
        label: 'Deposit already paid (${inv.currency})',
        initial: numStr(inv.deposit),
        type: numberInput,
        onChanged: (v) => c.update(() => c.inv.deposit = parseNum(v)),
      ),
    ]);
  }
}