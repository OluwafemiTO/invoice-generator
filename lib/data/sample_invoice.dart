import '../models/bank.dart';
import '../models/client.dart';
import '../models/invoice.dart';
import '../models/line_item.dart';
import '../models/sender.dart';

/// Example figures so the app opens in a working state. Replace them.
Invoice sampleInvoice(String number) {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day);
  return Invoice(
    number: number,
    issue: day,
    due: day.add(const Duration(days: 7)),
    currency: 'NGN',
    project: 'Fullstack website (Flutter web and backend API)',
    client: Client(
      name: 'Sample Client Ltd',
      email: 'accounts@example.com',
      address: '12 Example Street, Lagos',
    ),
    items: [
      LineItem(
          desc: 'Flutter web frontend: screens, responsive layouts, state management',
          rate: 350000),
      LineItem(desc: 'Backend API, authentication and database', rate: 300000),
      LineItem(desc: 'Deployment, domain and hosting setup', rate: 75000),
    ],
    deposit: 0,
    bank: Bank(holder: 'Olatunji Oluwafemi Temitope'),
    from: Sender(name: 'Olatunji Oluwafemi Temitope'),
    notes:
        'Payment by bank transfer. Please use the invoice number as the transfer reference.',
  );
}