import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../widgets/fieldset_panel.dart';
import '../widgets/form_styles.dart';
import '../widgets/labeled_field.dart';

/// Bank account details and the notes printed beside them.
class BankSection extends StatelessWidget {
  final InvoiceController c;
  const BankSection({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final inv = c.inv;
    return FieldsetPanel(legend: 'Pay by bank transfer', children: [
      formStack([
        AppTextField(
          key: ValueKey('${c.rev}-b-holder'),
          label: 'Account name',
          initial: inv.bank.holder,
          onChanged: (v) => c.update(() => c.inv.bank.holder = v),
        ),
        formRow(
          context,
          AppTextField(
            key: ValueKey('${c.rev}-b-number'),
            label: 'Account number',
            initial: inv.bank.number,
            type: TextInputType.number,
            onChanged: (v) => c.update(() => c.inv.bank.number = v),
          ),
          AppTextField(
            key: ValueKey('${c.rev}-b-bank'),
            label: 'Bank',
            initial: inv.bank.bank,
            onChanged: (v) => c.update(() => c.inv.bank.bank = v),
          ),
        ),
        AppTextField(
          key: ValueKey('${c.rev}-notes'),
          label: 'Notes',
          initial: inv.notes,
          rows: 3,
          onChanged: (v) => c.update(() => c.inv.notes = v),
        ),
      ]),
    ]);
  }
}