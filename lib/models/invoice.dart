import 'dart:convert';
import 'dart:math';

import '../core/format.dart';
import 'bank.dart';
import 'client.dart';
import 'line_item.dart';
import 'profile.dart';
import 'sender.dart';

class Invoice {
  Invoice({
    this.id,
    this.status = 'DRAFT',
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

  /// Set by the server once the invoice has been saved; null for a brand new one.
  String? id;
  String status; // DRAFT, SENT, PAID or VOID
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

  /// Items with something written on them. Blank rows stay off the sheet and the PDF.
  List<LineItem> get filledItems =>
      items.where((i) => i.desc.isNotEmpty || i.rate != 0).toList();

  /// A first invoice, filled in from your saved profile.
  factory Invoice.fromProfile(Profile p, String number) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return Invoice(
      number: number,
      issue: day,
      due: day.add(Duration(days: p.dueDays)),
      currency: p.currency,
      project: '',
      client: Client(),
      items: [LineItem()],
      deposit: 0,
      bank: p.bank.copy(),
      from: p.from.copy(),
      notes: p.notes,
    );
  }

  /// A fresh invoice that keeps your details, bank account and currency.
  factory Invoice.blankFrom(Invoice prev, String number, {int dueDays = 7}) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return Invoice(
      number: number,
      issue: day,
      due: day.add(Duration(days: dueDays)),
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

  /// Used for the local draft and as the body of POST /invoices and PUT /invoices/:id.
  /// The server ignores `id` and `status` there.
  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status,
        'number': number,
        'issue': isoDate(issue),
        'due': isoDate(due),
        'currency': currency,
        'project': project,
        'clientId': client.id,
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
      id: j['id'] as String?,
      status: j['status'] as String? ?? 'DRAFT',
      number: j['number'] as String? ?? '',
      issue: DateTime.tryParse(j['issue'] as String? ?? '') ?? DateTime.now(),
      due: DateTime.tryParse(j['due'] as String? ?? '') ?? DateTime.now(),
      currency: j['currency'] as String? ?? 'NGN',
      project: j['project'] as String? ?? '',
      client: Client.fromJson(obj('client'))..id = j['clientId'] as String?,
      items: items,
      deposit: (j['deposit'] as num?)?.toDouble() ?? 0,
      bank: Bank.fromJson(obj('bank')),
      from: Sender.fromJson(obj('from')),
      notes: j['notes'] as String? ?? '',
    );
  }
}