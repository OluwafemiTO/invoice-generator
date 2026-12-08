import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../widgets/fieldset_panel.dart';
import '../widgets/form_styles.dart';
import '../widgets/labeled_field.dart';

/// Your own name, email and phone (the "From" block).
class SenderSection extends StatelessWidget {
  final InvoiceController c;
  const SenderSection({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final inv = c.inv;
    return FieldsetPanel(legend: 'From', children: [
      formStack([
        AppTextField(
          key: ValueKey('${c.rev}-f-name'),
          label: 'Your name',
          initial: inv.from.name,
          onChanged: (v) => c.update(() => c.inv.from.name = v),
        ),
        formRow(
          context,
          AppTextField(
            key: ValueKey('${c.rev}-f-email'),
            label: 'Email',
            initial: inv.from.email,
            type: TextInputType.emailAddress,
            onChanged: (v) => c.update(() => c.inv.from.email = v),
          ),
          AppTextField(
            key: ValueKey('${c.rev}-f-phone'),
            label: 'Phone',
            initial: inv.from.phone,
            type: TextInputType.phone,
            onChanged: (v) => c.update(() => c.inv.from.phone = v),
          ),
        ),
      ]),
      formHint(context, 'Your details and bank account are remembered for the next invoice.'),
    ]);
  }
}