import '../core/format.dart';
import '../models/invoice.dart';

/// Short plain-text version, handy to paste into WhatsApp or email.
String invoiceSummary(Invoice i) {
  final cur = i.currency;
  final rows = i.filledItems.map((x) => '- ${x.desc}: ${money(x.amount, cur)}').join('\n');
  return 'Invoice ${i.number}\n'
      'To: ${i.client.name}\n'
      '${i.project.isEmpty ? '' : 'Project: ${i.project}\n'}'
      '$rows\n'
      'Amount due: ${money(i.balance, cur)} by ${fmtDate(i.due)}\n\n'
      'Bank transfer\n${i.bank.holder}\n${i.bank.number}\n${i.bank.bank}\n'
      'Reference: ${i.number}';
}