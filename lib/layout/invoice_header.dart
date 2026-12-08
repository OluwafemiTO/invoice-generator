import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../core/core.dart';
import '../widgets/app_button.dart';

/// The title and the main buttons across the top.
class InvoiceHeader extends StatelessWidget {
  final InvoiceController c;
  const InvoiceHeader({super.key, required this.c});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            Text('Invoice Generator', style: grotesk(20, c: context.pal.text)),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppButton('New invoice', style: AppButtonStyle.ghost, onPressed: c.newInvoice),
                AppButton(
                  c.saving ? 'Saving…' : 'Save invoice',
                  onPressed: c.saving ? () {} : c.saveInvoice,
                ),
                AppButton('Copy as text', onPressed: c.copyText),
                AppButton('Print / Save as PDF',
                    style: AppButtonStyle.primary, onPressed: c.printInvoice),
                AppButton('Sign out', style: AppButtonStyle.ghost, onPressed: c.signOut),
              ],
            ),
          ],
        ),
      );
}