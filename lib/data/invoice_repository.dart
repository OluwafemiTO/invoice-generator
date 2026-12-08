import 'dart:convert';

import '../models/client.dart';
import '../models/invoice.dart';
import '../services/storage_service.dart';

/// Drafts, saved clients, saved invoices and the invoice counter.
/// Everything is kept on the device through [StorageService].
class InvoiceRepository {
  InvoiceRepository(this._s);
  final StorageService _s;

  /// Storage has to be opened before the app starts, so this is built in main()
  /// and handed down, instead of being a global like `content` on the website.
  static Future<InvoiceRepository> open() async =>
      InvoiceRepository(await StorageService.open());

  static const _kSeq = 'inv.seq';
  static const _kDraft = 'inv.draft';
  static const _kClients = 'inv.clients';
  static const _kHistory = 'inv.history';

  // Auto invoice numbers: INV-<year>-<sequence>, e.g. INV-2026-001.
  int get seq => _s.getInt(_kSeq) ?? 1;
  Future<void> bumpSeq() => _s.setInt(_kSeq, seq + 1);
  String nextNumber() =>
      'INV-${DateTime.now().year}-${seq.toString().padLeft(3, '0')}';

  Invoice? loadDraft() {
    final raw = _s.getString(_kDraft);
    if (raw == null) return null;
    try {
      return Invoice.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDraft(Invoice i) => _s.setString(_kDraft, jsonEncode(i.toJson()));

  List<Client> loadClients() => _list(_kClients).map(Client.fromJson).toList();

  Future<void> saveClients(List<Client> l) =>
      _s.setString(_kClients, jsonEncode(l.map((c) => c.toJson()).toList()));

  List<Invoice> loadHistory() => _list(_kHistory).map(Invoice.fromJson).toList();

  Future<void> saveHistory(List<Invoice> l) =>
      _s.setString(_kHistory, jsonEncode(l.map((i) => i.toJson()).toList()));

  List<Map<String, dynamic>> _list(String key) {
    final raw = _s.getString(key);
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