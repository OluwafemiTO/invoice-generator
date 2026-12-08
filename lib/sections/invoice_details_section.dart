import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../core/core.dart';
import '../widgets/app_select.dart';
import '../widgets/date_box.dart';
import '../widgets/fieldset_panel.dart';
import '../widgets/form_styles.dart';
import '../widgets/labeled_field.dart';

/// Invoice number, currency, dates and project.
class InvoiceDetailsSection extends StatelessWidget {
  final InvoiceController c;
  const InvoiceDetailsSection({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final inv = c.inv;
    return FieldsetPanel(legend: 'Invoice', children: [
      formStack([
        formRow(
          context,
          AppTextField(
            key: ValueKey('${c.rev}-number'),
            label: 'Invoice number',
            initial: inv.number,
            onChanged: (v) => c.update(() => c.inv.number = v),
          ),
          LabeledField(
            label: 'Currency',
            child: AppSelect(
              text: inv.currency == 'NGN' ? 'NGN (₦)' : 'USD (\$)',
              items: const ['NGN (₦)', 'USD (\$)'],
              onSelected: (i) => c.update(() => c.inv.currency = i == 0 ? 'NGN' : 'USD'),
            ),
          ),
        ),
        formRow(
          context,
          LabeledField(
            label: 'Issue date',
            child: DateBox(
              value: inv.issue,
              onChanged: (d) => c.update(() => c.inv.issue = d),
            ),
          ),
          LabeledField(
            label: 'Due date',
            child: DateBox(
              value: inv.due,
              onChanged: (d) => c.update(() => c.inv.due = d),
            ),
          ),
        ),
        AppTextField(
          key: ValueKey('${c.rev}-project'),
          label: 'Project',
          initial: inv.project,
          onChanged: (v) => c.update(() => c.inv.project = v),
        ),
      ]),
      formHint(
        context,
        'The number counts up by itself (INV-year-001, 002, ...) each time you save an invoice with the suggested number.',
      ),
    ]);
  }
}