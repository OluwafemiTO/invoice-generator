import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/data.dart';
import '../models/client.dart';
import '../models/invoice.dart';
import '../models/invoice_summary.dart';
import '../models/line_item.dart';
import '../models/profile.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/invoice_text.dart';
import '../services/pdf_service.dart';

/// Holds the invoice being edited and every action on it. Widgets read from it
/// and call it; they never touch storage, the API or the PDF code directly.
class InvoiceController extends ChangeNotifier {
  InvoiceController(this._repo);

  final InvoiceRepository _repo;

  late Invoice inv;
  List<Client> clients = [];
  List<InvoiceSummary> history = [];
  Profile? _profile;

  /// True until the first load finishes. [loadError] is set if it failed.
  bool loading = true;
  String? loadError;

  bool saving = false;

  /// Index into [clients] of the client picked in the dropdown.
  int? savedSel;

  /// Bumped when a whole invoice is swapped in, so every text field is rebuilt.
  int rev = 0;

  /// The line item that was just added, so its description gets the cursor.
  int? focusItemId;

  String toastText = '';
  bool toastOn = false;
  Timer? _toastTimer;
  bool _disposed = false;

  Client? get selectedClient {
    final i = savedSel;
    return i != null && i < clients.length ? clients[i] : null;
  }

  /// What still needs filling in before the invoice can be sent.
  List<String> get missing => [
        if (inv.bank.number.isEmpty) 'account number',
        if (inv.bank.bank.isEmpty) 'bank',
        if (inv.client.name.isEmpty) 'client name',
      ];

  @override
  void dispose() {
    _disposed = true;
    _toastTimer?.cancel();
    super.dispose();
  }

  // ---- loading ------------------------------------------------------------

  /// Loads the profile, saved clients and invoice list, then picks the invoice to show:
  /// the draft on this device, or a new one made from your profile.
  Future<void> load() async {
    loading = true;
    loadError = null;
    notifyListeners();
    try {
      final r = await Future.wait<Object>([
        _repo.profile(),
        _repo.clients(),
        _repo.history(),
      ]);
      final profile = r[0] as Profile;
      _profile = profile;
      clients = r[1] as List<Client>;
      history = r[2] as List<InvoiceSummary>;

      inv = _repo.loadDraft() ?? Invoice.fromProfile(profile, await _repo.nextNumber());
      savedSel = null;
      focusItemId = null;
      rev++;
    } on ApiException catch (e) {
      loadError = e.message;
    } catch (_) {
      loadError = 'Something went wrong. Please try again.';
    }
    loading = false;
    if (!_disposed) notifyListeners();
  }

  Future<void> _refreshHistory() async {
    try {
      history = await _repo.history();
    } catch (_) {
      // the old list stays on screen
    }
  }

  // ---- plumbing -----------------------------------------------------------

  void _persist() => _repo.saveDraft(inv);

  void _toast(String msg) {
    if (_disposed) return;
    toastText = msg;
    toastOn = true;
    notifyListeners();
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (_disposed) return;
      toastOn = false;
      notifyListeners();
    });
  }

  String _msg(Object e) =>
      e is ApiException ? e.fullMessage : 'Something went wrong. Please try again.';

  /// Every form edit goes through here: change the invoice, redraw, save the draft.
  void update(VoidCallback change) {
    change();
    notifyListeners();
    _persist();
  }

  // ---- invoice ------------------------------------------------------------

  Future<void> saveInvoice() async {
    if (saving) return;
    saving = true;
    notifyListeners();
    try {
      final saved = await _repo.saveInvoice(inv);
      inv.id = saved.id;
      inv.status = saved.status;
      _persist();
      await _refreshHistory();
      _toast('Saved ${inv.number}');
      unawaited(_rememberDetails());
    } catch (e) {
      _toast(_msg(e));
    }
    saving = false;
    if (!_disposed) notifyListeners();
  }

  /// Keeps your name, bank account, notes and currency for the next invoice.
  Future<void> _rememberDetails() async {
    try {
      _profile = await _repo.saveProfile(Profile(
        from: inv.from.copy(),
        bank: inv.bank.copy(),
        notes: inv.notes,
        currency: inv.currency,
        dueDays: _profile?.dueDays ?? 7,
      ));
    } catch (_) {
      // best effort: the invoice itself is already saved
    }
  }

  Future<void> newInvoice() async {
    try {
      final number = await _repo.nextNumber();
      inv = Invoice.blankFrom(inv, number, dueDays: _profile?.dueDays ?? 7);
      savedSel = null;
      focusItemId = null;
      rev++;
      notifyListeners();
      _persist();
      _toast('New invoice ${inv.number}');
    } catch (e) {
      _toast(_msg(e));
    }
  }

  Future<void> printInvoice() async {
    try {
      await printInvoicePdf(inv);
    } catch (_) {
      _toast('Could not create the PDF');
    }
  }

  Future<void> copyText() async {
    try {
      await Clipboard.setData(ClipboardData(text: invoiceSummary(inv)));
      _toast('Copied');
    } catch (_) {
      _toast('Copy was blocked by the device');
    }
  }

  // ---- line items ---------------------------------------------------------

  void addItem() {
    final it = LineItem();
    update(() {
      inv.items.add(it);
      focusItemId = it.id;
    });
  }

  void removeItem(LineItem it) => update(() {
        inv.items.remove(it);
        if (inv.items.isEmpty) inv.items.add(LineItem());
      });

  // ---- saved clients ------------------------------------------------------

  Future<void> saveClient() async {
    final name = inv.client.name.trim();
    if (name.isEmpty) {
      _toast('Enter a client name first');
      return;
    }
    final rec = Client(name: name, email: inv.client.email, address: inv.client.address);
    final i = clients.indexWhere((c) => c.name.toLowerCase() == name.toLowerCase());
    try {
      final Client saved;
      if (i >= 0) {
        saved = await _repo.updateClient(clients[i].id!, rec);
        clients[i] = saved;
      } else {
        saved = await _repo.createClient(rec);
        clients.add(saved);
      }
      clients.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      savedSel = clients.indexWhere((c) => c.id == saved.id);
      inv.client.id = saved.id;
      notifyListeners();
      _persist();
      _toast('Client saved');
    } catch (e) {
      _toast(_msg(e));
    }
  }

  Future<void> removeClient() async {
    final client = selectedClient;
    if (client == null) {
      _toast('Choose a saved client to remove');
      return;
    }
    try {
      await _repo.deleteClient(client.id!);
      clients.removeWhere((c) => c.id == client.id);
      savedSel = null;
      if (inv.client.id == client.id) inv.client.id = null;
      notifyListeners();
      _persist();
      _toast('Client removed');
    } catch (e) {
      _toast(_msg(e));
    }
  }

  void pickClient(int i) {
    inv.client = clients[i].copy();
    savedSel = i;
    focusItemId = null;
    rev++;
    notifyListeners();
    _persist();
  }

  // ---- saved invoices -----------------------------------------------------

  Future<void> openInvoice(int i) async {
    try {
      inv = await _repo.invoice(history[i].id);
      focusItemId = null;
      rev++;
      notifyListeners();
      _persist();
      _toast('Opened ${inv.number}');
    } catch (e) {
      _toast(_msg(e));
    }
  }

  Future<void> deleteInvoice(int i) async {
    final h = history[i];
    try {
      await _repo.deleteInvoice(h.id);
      history.removeWhere((x) => x.id == h.id);
      // If it is the one on screen, it becomes a new, unsaved invoice.
      if (inv.id == h.id) {
        inv.id = null;
        inv.status = 'DRAFT';
        _persist();
      }
      notifyListeners();
    } catch (e) {
      _toast(_msg(e));
    }
  }

  Future<void> togglePaid(int i) async {
    final h = history[i];
    final next = h.isPaid ? 'DRAFT' : 'PAID';
    try {
      final updated = await _repo.setStatus(h.id, next);
      if (inv.id == h.id) {
        inv.status = updated.status;
        _persist();
      }
      await _refreshHistory();
      notifyListeners();
      _toast(next == 'PAID' ? 'Marked ${h.number} as paid' : 'Marked ${h.number} as unpaid');
    } catch (e) {
      _toast(_msg(e));
    }
  }

  // ---- account ------------------------------------------------------------

  /// Clears the draft from this device, then signs out. The router moves to the login page.
  Future<void> signOut() async {
    await _repo.clearDraft();
    await auth.logout();
  }
}