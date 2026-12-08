import 'dart:convert';

import '../models/client.dart';
import '../models/invoice.dart';
import '../models/invoice_summary.dart';
import '../models/profile.dart';
import '../services/invoice_api.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';

/// The draft lives on this device; everything else (profile, clients, invoices and
/// the invoice counter) lives on the server.
class InvoiceRepository {
  InvoiceRepository(this._storage, this._api);

  final StorageService _storage;
  final InvoiceApi _api;

  /// Storage has to be opened before the app starts, so this is built in main()
  /// and handed down, instead of being a global like `auth`.
  static Future<InvoiceRepository> open() async =>
      InvoiceRepository(await StorageService.open(), invoiceApi);

    /// One draft per account on this device.
  String get _kDraft => 'inv.draft.${auth.user?.id ?? 'anon'}';

  // ── Draft (this device only) ───────────────────────────────────────────────

  Invoice? loadDraft() {
    final raw = _storage.getString(_kDraft);
    if (raw == null) return null;
    try {
      return Invoice.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDraft(Invoice i) => _storage.setString(_kDraft, jsonEncode(i.toJson()));

  Future<void> clearDraft() => _storage.remove(_kDraft);

  // ── Server ─────────────────────────────────────────────────────────────────

  Future<Profile> profile() => _api.profile();
  Future<Profile> saveProfile(Profile p) => _api.updateProfile(p);

  Future<List<Client>> clients() => _api.clients();
  Future<Client> createClient(Client c) => _api.createClient(c);
  Future<Client> updateClient(String id, Client c) => _api.updateClient(id, c);
  Future<void> deleteClient(String id) => _api.deleteClient(id);

  Future<List<InvoiceSummary>> history() => _api.invoices();
  Future<String> nextNumber() => _api.nextNumber();
  Future<Invoice> invoice(String id) => _api.invoice(id);

  /// Creates the invoice, or replaces it if it has been saved before.
  Future<Invoice> saveInvoice(Invoice i) =>
      i.id == null ? _api.createInvoice(i) : _api.updateInvoice(i.id!, i);

  Future<Invoice> setStatus(String id, String status) => _api.setInvoiceStatus(id, status);
  Future<void> deleteInvoice(String id) => _api.deleteInvoice(id);
}