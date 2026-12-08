import '../models/client.dart';
import '../models/invoice.dart';
import '../models/invoice_summary.dart';
import '../models/profile.dart';
import 'api_client.dart';
import 'auth_service.dart';

/// Called after a 401: gets a new access token, or ends the session.
Future<bool> _renewSession() async {
  try {
    final ok = await auth.refresh();
    if (!ok) auth.expire();
    return ok;
  } catch (_) {
    return false;
  }
}

class InvoiceApi {
  final _c = ApiClient(token: () => auth.accessToken, onUnauthorized: _renewSession);

  Map<String, dynamic> _map(Object? v) => v as Map<String, dynamic>;
  List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) f) =>
      [for (final e in v as List) f(e as Map<String, dynamic>)];

  // ── Profile ────────────────────────────────────────────────────────────────

  /// GET /profile
  Future<Profile> profile() async =>
      Profile.fromJson(_map(_map(await _c.get('/profile'))['profile']));

  /// PUT /profile
  Future<Profile> updateProfile(Profile p) async =>
      Profile.fromJson(_map(_map(await _c.put('/profile', body: p.toJson()))['profile']));

  // ── Clients ────────────────────────────────────────────────────────────────

  /// GET /clients (A to Z)
  Future<List<Client>> clients() async =>
      _list(_map(await _c.get('/clients'))['clients'], Client.fromJson);

  /// POST /clients
  Future<Client> createClient(Client c) async =>
      Client.fromJson(_map(_map(await _c.post('/clients', body: c.toJson()))['client']));

  /// PUT /clients/:id
  Future<Client> updateClient(String id, Client c) async =>
      Client.fromJson(_map(_map(await _c.put('/clients/$id', body: c.toJson()))['client']));

  /// DELETE /clients/:id
  Future<void> deleteClient(String id) => _c.delete('/clients/$id');

  // ── Invoices ───────────────────────────────────────────────────────────────

  /// GET /invoices (newest first, no line items)
  Future<List<InvoiceSummary>> invoices({int page = 1, int perPage = 50}) async => _list(
        _map(await _c.get('/invoices', query: {'page': page, 'per_page': perPage}))['invoices'],
        InvoiceSummary.fromJson,
      );

  /// GET /invoices/next-number
  Future<String> nextNumber() async =>
      _map(await _c.get('/invoices/next-number'))['number'] as String;

  /// GET /invoices/:id (with line items)
  Future<Invoice> invoice(String id) async =>
      Invoice.fromJson(_map(_map(await _c.get('/invoices/$id'))['invoice']));

  /// POST /invoices
  Future<Invoice> createInvoice(Invoice i) async =>
      Invoice.fromJson(_map(_map(await _c.post('/invoices', body: i.toJson()))['invoice']));

  /// PUT /invoices/:id (replaces the whole invoice)
  Future<Invoice> updateInvoice(String id, Invoice i) async =>
      Invoice.fromJson(_map(_map(await _c.put('/invoices/$id', body: i.toJson()))['invoice']));

  /// PATCH /invoices/:id/status
  Future<Invoice> setInvoiceStatus(String id, String status) async => Invoice.fromJson(
      _map(_map(await _c.patch('/invoices/$id/status', body: {'status': status}))['invoice']));

  /// DELETE /invoices/:id
  Future<void> deleteInvoice(String id) => _c.delete('/invoices/$id');
}

/// Use this everywhere: invoiceApi.invoices(), invoiceApi.createClient(...), ...
final invoiceApi = InvoiceApi();