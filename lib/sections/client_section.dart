import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../widgets/app_button.dart';
import '../widgets/app_select.dart';
import '../widgets/fieldset_panel.dart';
import '../widgets/form_styles.dart';
import '../widgets/labeled_field.dart';

/// Saved-client picker plus the client's name, email and address.
class ClientSection extends StatelessWidget {
  final InvoiceController c;
  const ClientSection({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final selected = c.selectedClient;
    final savedText = selected?.name ??
        (c.clients.isEmpty ? 'No saved clients yet' : 'Choose a saved client');
    return FieldsetPanel(legend: 'Client', children: [
      formStack([
        formRow(
          context,
          LabeledField(
            label: 'Saved clients',
            child: AppSelect(
              text: savedText,
              dim: selected == null,
              items: [for (final cl in c.clients) cl.name],
              onSelected: c.pickClient,
            ),
          ),
          LabeledField(
            label: ' ',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppButton('Save client', onPressed: c.saveClient),
                AppButton('Remove',
                    style: AppButtonStyle.ghost, onPressed: c.removeClient),
              ],
            ),
          ),
        ),
        AppTextField(
          key: ValueKey('${c.rev}-c-name'),
          label: 'Client or company name',
          initial: c.inv.client.name,
          onChanged: (v) => c.update(() {
            c.inv.client.name = v;
            c.inv.client.id =
                null; // no longer the saved client it was picked from
          }),
        ),
        AppTextField(
          key: ValueKey('${c.rev}-c-email'),
          label: 'Email',
          initial: c.inv.client.email,
          type: TextInputType.emailAddress,
          onChanged: (v) => c.update(() => c.inv.client.email = v),
        ),
        AppTextField(
          key: ValueKey('${c.rev}-c-addr'),
          label: 'Address',
          initial: c.inv.client.address,
          rows: 2,
          onChanged: (v) => c.update(() => c.inv.client.address = v),
        ),
      ]),
    ]);
  }
}
