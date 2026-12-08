/// One row of the saved-invoices list (GET /invoices). No line items: open it to get those.
class InvoiceSummary {
  const InvoiceSummary({
    required this.id,
    required this.number,
    required this.status,
    required this.issue,
    required this.due,
    required this.currency,
    required this.project,
    required this.clientName,
    required this.subtotal,
    required this.balance,
  });

  final String id, number, status, currency, project, clientName;
  final DateTime issue, due;
  final double subtotal, balance;

  bool get isPaid => status == 'PAID';

  String get statusLabel => switch (status) {
        'DRAFT' => 'Draft',
        'SENT' => 'Sent',
        'PAID' => 'Paid',
        'VOID' => 'Void',
        _ => status,
      };

  factory InvoiceSummary.fromJson(Map<String, dynamic> j) => InvoiceSummary(
        id: j['id'] as String,
        number: j['number'] as String? ?? '',
        status: j['status'] as String? ?? 'DRAFT',
        issue: DateTime.tryParse(j['issue'] as String? ?? '') ?? DateTime.now(),
        due: DateTime.tryParse(j['due'] as String? ?? '') ?? DateTime.now(),
        currency: j['currency'] as String? ?? 'NGN',
        project: j['project'] as String? ?? '',
        clientName: j['clientName'] as String? ?? '',
        subtotal: (j['subtotal'] as num?)?.toDouble() ?? 0,
        balance: (j['balance'] as num?)?.toDouble() ?? 0,
      );
}