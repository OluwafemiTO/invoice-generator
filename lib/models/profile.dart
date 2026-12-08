import 'bank.dart';
import 'sender.dart';

/// Your details, bank account and defaults, kept on the server (GET/PUT /profile).
class Profile {
  Profile({
    required this.from,
    required this.bank,
    this.notes = '',
    this.currency = 'NGN',
    this.dueDays = 7,
    this.nextNumber = '',
  });

  Sender from;
  Bank bank;
  String notes;
  String currency; // 'NGN' or 'USD'
  int dueDays;

  /// The number the next invoice would get. Read only.
  final String nextNumber;

  /// Body for PUT /profile.
  Map<String, dynamic> toJson() => {
        'from': from.toJson(),
        'bank': bank.toJson(),
        'notes': notes,
        'currency': currency,
        'dueDays': dueDays,
      };

  factory Profile.fromJson(Map<String, dynamic> j) {
    Map<String, dynamic> obj(String k) =>
        ((j[k] as Map?) ?? {}).cast<String, dynamic>();
    return Profile(
      from: Sender.fromJson(obj('from')),
      bank: Bank.fromJson(obj('bank')),
      notes: j['notes'] as String? ?? '',
      currency: j['currency'] as String? ?? 'NGN',
      dueDays: (j['dueDays'] as num?)?.toInt() ?? 7,
      nextNumber: j['nextNumber'] as String? ?? '',
    );
  }
}