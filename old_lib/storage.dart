import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Everything is kept on the device with shared_preferences.
class Store {
  Store._(this._p);
  final SharedPreferences _p;

  static Future<Store> open() async => Store._(await SharedPreferences.getInstance());

  // Auto invoice numbers: INV-<year>-<sequence>, e.g. INV-2026-001.
  int get seq => _p.getInt('inv.seq') ?? 1;
  Future<void> bumpSeq() => _p.setInt('inv.seq', seq + 1);
  String nextNumber() =>
      'INV-${DateTime.now().year}-${seq.toString().padLeft(3, '0')}';

  Invoice? loadDraft() {
    final raw = _p.getString('inv.draft');
    if (raw == null) return null;
    try {
      return Invoice.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDraft(Invoice i) => _p.setString('inv.draft', jsonEncode(i.toJson()));

  List<Client> loadClients() => _list('inv.clients')
      .map((e) => Client.fromJson(e))
      .toList();

  Future<void> saveClients(List<Client> l) =>
      _p.setString('inv.clients', jsonEncode(l.map((c) => c.toJson()).toList()));

  List<Invoice> loadHistory() => _list('inv.history')
      .map((e) => Invoice.fromJson(e))
      .toList();

  Future<void> saveHistory(List<Invoice> l) =>
      _p.setString('inv.history', jsonEncode(l.map((i) => i.toJson()).toList()));

  List<Map<String, dynamic>> _list(String key) {
    final raw = _p.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => (e as Map).cast<String, dynamic>())
          .toList();
    } catch (_) {
      return [];
    }
  }
}
