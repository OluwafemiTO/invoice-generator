import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/data.dart';
import '../models/client.dart';
import '../models/invoice.dart';
import '../models/line_item.dart';
import '../services/invoice_text.dart';
import '../services/pdf_service.dart';

/// Holds the invoice being edited and every action on it. Widgets read from it
/// and call it; they never touch storage or the PDF code directly.
class InvoiceController extends ChangeNotifier {
  InvoiceController(InvoiceRepository repo)
      : _repo = repo,
        inv = repo.loadDraft() ?? sampleInvoice(repo.nextNumber()),
        clients = repo.loadClients(),
        history = repo.loadHistory();

  final InvoiceRepository _repo;

  Invoice inv;
  final List<Client> clients;
  final List<Invoice> history;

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

  /// Every form edit goes through here: change the invoice, redraw, save the draft.
  void update(VoidCallback change) {
    change();
    notifyListeners();
    _persist();
  }

  // ---- invoice ------------------------------------------------------------

  Future<void> saveInvoice() async {
    final rec = inv.clone();
    final i = history.indexWhere((x) => x.number == inv.number);
    if (i >= 0) {
      history[i] = rec;
    } else {
      history.insert(0, rec);
    }
    notifyListeners();
    await _repo.saveHistory(history);
    // Using the suggested number moves the counter on, so the next one is +1.
    if (inv.number == _repo.nextNumber()) await _repo.bumpSeq();
    _toast('Saved ${inv.number}');
  }

  void newInvoice() {
    inv = Invoice.blankFrom(inv, _repo.nextNumber());
    savedSel = null;
    focusItemId = null;
    rev++;
    notifyListeners();
    _persist();
    _toast('New invoice ${inv.number}');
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
    final i = clients.indexWhere((c) => c.name.toLowerCase() == name.toLowerCase());
    final rec = Client(name: name, email: inv.client.email, address: inv.client.address);
    if (i >= 0) {
      clients[i] = rec;
      savedSel = i;
    } else {
      clients.add(rec);
      savedSel = clients.length - 1;
    }
    notifyListeners();
    await _repo.saveClients(clients);
    _toast('Client saved');
  }

  Future<void> removeClient() async {
    final i = savedSel;
    if (i == null || i >= clients.length) {
      _toast('Choose a saved client to remove');
      return;
    }
    clients.removeAt(i);
    savedSel = null;
    notifyListeners();
    await _repo.saveClients(clients);
    _toast('Client removed');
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

  void openInvoice(int i) {
    inv = history[i].clone();
    focusItemId = null;
    rev++;
    notifyListeners();
    _persist();
    _toast('Opened ${inv.number}');
  }

  Future<void> deleteInvoice(int i) async {
    history.removeAt(i);
    notifyListeners();
    await _repo.saveHistory(history);
  }
}