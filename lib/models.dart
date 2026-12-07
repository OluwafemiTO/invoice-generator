import 'dart:convert';
import 'dart:math';

import 'package:intl/intl.dart';

int _nextItemId = 0;

String fmtDate(DateTime d) => DateFormat('d MMM yyyy').format(d);
String _isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Formats an amount. Pass unicode: false when the font cannot draw the Naira sign.
String money(double n, String currency, {bool unicode = true}) {
  final ngn = currency == 'NGN';
  final symbol = unicode ? (ngn ? '₦' : r'$') : (ngn ? 'NGN ' : 'USD ');
  return NumberFormat.currency(locale: 'en_US', symbol: symbol, decimalDigits: 2)
      .format(n);
}

String numStr(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
double parseNum(String s) => double.tryParse(s.replaceAll(',', '')) ?? 0;

class LineItem {
  LineItem({this.desc = '', this.qty = 1, this.rate = 0}) : id = _nextItemId++;

  /// Runtime id so the form can keep each row's text fields apart. Not saved.
  final int id;
  String desc;
  double qty;
  double rate;

  double get amount => qty * rate;

  Map<String, dynamic> toJson() => {'desc': desc, 'qty': qty, 'rate': rate};

  factory LineItem.fromJson(Map<String, dynamic> j) => LineItem(
        desc: j['desc'] as String? ?? '',
        qty: (j['qty'] as num?)?.toDouble() ?? 0,
        rate: (j['rate'] as num?)?.toDouble() ?? 0,
      );
}

class Client {
  Client({this.name = '', this.email = '', this.address = ''});

  String name;
  String email;
  String address;

  Client copy() => Client(name: name, email: email, address: address);

  Map<String, dynamic> toJson() =>
      {'name': name, 'email': email, 'address': address};

  factory Client.fromJson(Map<String, dynamic> j) => Client(
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        address: j['address'] as String? ?? '',
      );
}

class Bank {
  Bank({this.holder = '', this.number = '', this.bank = ''});

  String holder;
  String number;
  String bank;

  Bank copy() => Bank(holder: holder, number: number, bank: bank);

  Map<String, dynamic> toJson() =>
      {'holder': holder, 'number': number, 'bank': bank};

  factory Bank.fromJson(Map<String, dynamic> j) => Bank(
        holder: j['holder'] as String? ?? '',
        number: j['number'] as String? ?? '',
        bank: j['bank'] as String? ?? '',
      );
}

class Sender {
  Sender({this.name = '', this.email = '', this.phone = ''});

  String name;
  String email;
  String phone;

  Sender copy() => Sender(name: name, email: email, phone: phone);

  Map<String, dynamic> toJson() =>
      {'name': name, 'email': email, 'phone': phone};

  factory Sender.fromJson(Map<String, dynamic> j) => Sender(
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
      );
}

class Invoice {
  Invoice({
    required this.number,
    required this.issue,
    required this.due,
    required this.currency,
    required this.project,
    required this.client,
    required this.items,
    required this.deposit,
    required this.bank,
    required this.from,
    required this.notes,
  });

  String number;
  DateTime issue;
  DateTime due;
  String currency; // 'NGN' or 'USD'
  String project;
  Client client;
  List<LineItem> items;
  double deposit;
  Bank bank;
  Sender from;
  String notes;

  double get subtotal => items.fold(0.0, (a, i) => a + i.amount);
  double get depositApplied => min(deposit, subtotal);
  double get balance => subtotal - depositApplied;

  /// Example figures so the app opens in a working state. Replace them.
  factory Invoice.sample(String number) {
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

  /// A fresh invoice that keeps your details, bank account and currency.
  factory Invoice.blankFrom(Invoice prev, String number) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return Invoice(
      number: number,
      issue: day,
      due: day.add(const Duration(days: 7)),
      currency: prev.currency,
      project: '',
      client: Client(),
      items: [LineItem()],
      deposit: 0,
      bank: prev.bank.copy(),
      from: prev.from.copy(),
      notes: prev.notes,
    );
  }

  Invoice clone() =>
      Invoice.fromJson(jsonDecode(jsonEncode(toJson())) as Map<String, dynamic>);

  Map<String, dynamic> toJson() => {
        'number': number,
        'issue': _isoDate(issue),
        'due': _isoDate(due),
        'currency': currency,
        'project': project,
        'client': client.toJson(),
        'items': items.map((i) => i.toJson()).toList(),
        'deposit': deposit,
        'bank': bank.toJson(),
        'from': from.toJson(),
        'notes': notes,
      };

  factory Invoice.fromJson(Map<String, dynamic> j) {
    Map<String, dynamic> obj(String k) =>
        ((j[k] as Map?) ?? {}).cast<String, dynamic>();
    final items = ((j['items'] as List?) ?? [])
        .map((e) => LineItem.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    if (items.isEmpty) items.add(LineItem());
    return Invoice(
      number: j['number'] as String? ?? '',
      issue: DateTime.tryParse(j['issue'] as String? ?? '') ?? DateTime.now(),
      due: DateTime.tryParse(j['due'] as String? ?? '') ?? DateTime.now(),
      currency: j['currency'] as String? ?? 'NGN',
      project: j['project'] as String? ?? '',
      client: Client.fromJson(obj('client')),
      items: items,
      deposit: (j['deposit'] as num?)?.toDouble() ?? 0,
      bank: Bank.fromJson(obj('bank')),
      from: Sender.fromJson(obj('from')),
      notes: j['notes'] as String? ?? '',
    );
  }
}

/// Short plain-text version, handy to paste into WhatsApp or email.
String invoiceSummary(Invoice i) {
  final cur = i.currency;
  final rows = i.items
      .where((x) => x.desc.isNotEmpty || x.rate != 0)
      .map((x) => '- ${x.desc}: ${money(x.amount, cur)}')
      .join('\n');
  return 'Invoice ${i.number}\n'
      'To: ${i.client.name}\n'
      '${i.project.isEmpty ? '' : 'Project: ${i.project}\n'}'
      '$rows\n'
      'Amount due: ${money(i.balance, cur)} by ${fmtDate(i.due)}\n\n'
      'Bank transfer\n${i.bank.holder}\n${i.bank.number}\n${i.bank.bank}\n'
      'Reference: ${i.number}';
}
