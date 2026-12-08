import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import 'invoice_paper.dart';
import 'models.dart';
import 'pdf_builder.dart';
import 'storage.dart';
import 'theme.dart';
import 'ui.dart';

const _numType = TextInputType.numberWithOptions(decimal: true);

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key, required this.store});

  final Store store;

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  late Invoice inv;
  late List<Client> _clients;
  late List<Invoice> _history;

  /// Index into _clients of the client picked in the dropdown.
  int? _savedSel;

  /// Bumped when a whole invoice is swapped in, so every text field is rebuilt.
  int _rev = 0;

  /// The line item that was just added, so its description gets the cursor.
  int? _focusItemId;

  String _toastText = '';
  bool _toastOn = false;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    inv = widget.store.loadDraft() ?? Invoice.sample(widget.store.nextNumber());
    _clients = widget.store.loadClients();
    _history = widget.store.loadHistory();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _persist() => widget.store.saveDraft(inv);

  void _toast(String msg) {
    if (!mounted) return;
    setState(() {
      _toastText = msg;
      _toastOn = true;
    });
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _toastOn = false);
    });
  }

  // ---- actions ----------------------------------------------------------

  Future<void> _saveInvoice() async {
    final rec = inv.clone();
    final i = _history.indexWhere((x) => x.number == inv.number);
    setState(() {
      if (i >= 0) {
        _history[i] = rec;
      } else {
        _history.insert(0, rec);
      }
    });
    await widget.store.saveHistory(_history);
    // Using the suggested number moves the counter on, so the next one is +1.
    if (inv.number == widget.store.nextNumber()) await widget.store.bumpSeq();
    _toast('Saved ${inv.number}');
  }

  void _newInvoice() {
    setState(() {
      inv = Invoice.blankFrom(inv, widget.store.nextNumber());
      _savedSel = null;
      _focusItemId = null;
      _rev++;
    });
    _persist();
    _toast('New invoice ${inv.number}');
  }

  Future<void> _print() async {
    try {
      await Printing.layoutPdf(
        name: inv.number,
        onLayout: (_) => buildInvoicePdf(inv),
      );
    } catch (e) {
      _toast('Could not create the PDF');
    }
  }

  Future<void> _copyText() async {
    try {
      await Clipboard.setData(ClipboardData(text: invoiceSummary(inv)));
      _toast('Copied');
    } catch (_) {
      _toast('Copy was blocked by the device');
    }
  }

  Future<void> _saveClient() async {
    final name = inv.client.name.trim();
    if (name.isEmpty) {
      _toast('Enter a client name first');
      return;
    }
    final i = _clients.indexWhere((c) => c.name.toLowerCase() == name.toLowerCase());
    final rec = Client(name: name, email: inv.client.email, address: inv.client.address);
    setState(() {
      if (i >= 0) {
        _clients[i] = rec;
        _savedSel = i;
      } else {
        _clients.add(rec);
        _savedSel = _clients.length - 1;
      }
    });
    await widget.store.saveClients(_clients);
    _toast('Client saved');
  }

  Future<void> _removeClient() async {
    final i = _savedSel;
    if (i == null || i >= _clients.length) {
      _toast('Choose a saved client to remove');
      return;
    }
    setState(() {
      _clients.removeAt(i);
      _savedSel = null;
    });
    await widget.store.saveClients(_clients);
    _toast('Client removed');
  }

  void _pickClient(int i) {
    setState(() {
      inv.client = _clients[i].copy();
      _savedSel = i;
      _focusItemId = null;
      _rev++;
    });
    _persist();
  }

  void _openInvoice(int i) {
    setState(() {
      inv = _history[i].clone();
      _focusItemId = null;
      _rev++;
    });
    _persist();
    _toast('Opened ${inv.number}');
  }

  Future<void> _deleteInvoice(int i) async {
    setState(() => _history.removeAt(i));
    await widget.store.saveHistory(_history);
  }

  Future<void> _pickDate(DateTime current, ValueChanged<DateTime> onPick) async {
    final d = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      setState(() => onPick(d));
      _persist();
    }
  }

  // ---- form pieces --------------------------------------------------------

  bool get _narrow => MediaQuery.of(context).size.width <= 560;

  /// Children separated by a 10px gap, like the HTML field spacing.
  Widget _stack(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            children[i],
          ],
        ],
      );

  Widget _two(Widget a, Widget b) => _narrow
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [a, const SizedBox(height: 10), b],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Expanded(child: a), const SizedBox(width: 10), Expanded(child: b)],
        );

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(text, style: bodyStyle(Tokens.of(context).muted, size: 12)),
      );

  Widget _input(
    String id,
    String initial,
    ValueChanged<String> onChanged, {
    String? hint,
    TextInputType? type,
    int rows = 1,
    bool autofocus = false,
  }) {
    final t = Tokens.of(context);
    return TextFormField(
      key: ValueKey('$_rev-$id'),
      initialValue: initial,
      autofocus: autofocus,
      keyboardType: rows > 1 ? TextInputType.multiline : type,
      minLines: rows,
      maxLines: rows > 1 ? null : 1,
      cursorColor: t.accent,
      style: bodyStyle(t.ink, size: 14, height: 1.4, tabular: type == _numType),
      decoration: appInput(t, hint: hint),
      onChanged: (v) {
        setState(() => onChanged(v));
        _persist();
      },
    );
  }

  Widget _field(
    String id,
    String label,
    String initial,
    ValueChanged<String> onChanged, {
    TextInputType? type,
    int rows = 1,
  }) =>
      LField(label: label, child: _input(id, initial, onChanged, type: type, rows: rows));

  Widget _itemRow(LineItem it, bool first) {
    final t = Tokens.of(context);
    final k = '$_rev-i${it.id}';
    return Container(
      padding: EdgeInsets.only(top: first ? 0 : 10, bottom: 10),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: t.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _input(
            '$k-d',
            it.desc,
            (v) => it.desc = v,
            hint: 'What the work covers',
            autofocus: _focusItemId == it.id,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 10,
                child: _field('$k-q', 'Qty', numStr(it.qty),
                    (v) => it.qty = parseNum(v), type: _numType),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 10,
                child: _field('$k-r', 'Rate', numStr(it.rate),
                    (v) => it.rate = parseNum(v), type: _numType),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 14,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Text(
                    money(it.amount, inv.currency),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(t.ink, size: 14, weight: FontWeight.w600, tabular: true),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Btn(
                '×',
                kind: BtnKind.ghost,
                semanticLabel: 'Remove item',
                onPressed: () {
                  setState(() {
                    inv.items.remove(it);
                    if (inv.items.isEmpty) inv.items.add(LineItem());
                  });
                  _persist();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _historyRow(Invoice h, int i) {
    final t = Tokens.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: i == 0 ? null : Border(top: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: h.number,
                      style: bodyStyle(t.ink, size: 14, weight: FontWeight.w700, tabular: true),
                    ),
                    TextSpan(
                      text: ' ${h.client.name.isEmpty ? 'No client' : h.client.name}',
                      style: bodyStyle(t.ink, size: 14),
                    ),
                  ]),
                ),
                Text(
                  '${fmtDate(h.issue)} · ${money(h.balance, h.currency)}',
                  style: bodyStyle(t.muted, size: 12, tabular: true),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Btn('Open', onPressed: () => _openInvoice(i)),
          const SizedBox(width: 8),
          Btn('×',
              kind: BtnKind.ghost,
              semanticLabel: 'Delete ${h.number}',
              onPressed: () => _deleteInvoice(i)),
        ],
      ),
    );
  }

  Widget _controls() {
    final t = Tokens.of(context);
    final savedText = _savedSel != null && _savedSel! < _clients.length
        ? _clients[_savedSel!].name
        : (_clients.isEmpty ? 'No saved clients yet' : 'Choose a saved client');
    final savedDim = _savedSel == null || _savedSel! >= _clients.length;

    final children = <Widget>[
      Fieldset(legend: 'Invoice', children: [
        _stack([
          _two(
            _field('number', 'Invoice number', inv.number, (v) => inv.number = v),
            LField(
              label: 'Currency',
              child: AppSelect(
                text: inv.currency == 'NGN' ? 'NGN (₦)' : 'USD (\$)',
                items: const ['NGN (₦)', 'USD (\$)'],
                onSelected: (i) {
                  setState(() => inv.currency = i == 0 ? 'NGN' : 'USD');
                  _persist();
                },
              ),
            ),
          ),
          _two(
            LField(
              label: 'Issue date',
              child: DateBox(
                text: _dmy(inv.issue),
                onTap: () => _pickDate(inv.issue, (d) => inv.issue = d),
              ),
            ),
            LField(
              label: 'Due date',
              child: DateBox(
                text: _dmy(inv.due),
                onTap: () => _pickDate(inv.due, (d) => inv.due = d),
              ),
            ),
          ),
          _field('project', 'Project', inv.project, (v) => inv.project = v),
        ]),
        _hint(
            'The number counts up by itself (INV-year-001, 002, ...) each time you save an invoice with the suggested number.'),
      ]),
      Fieldset(legend: 'Client', children: [
        _stack([
          _two(
            LField(
              label: 'Saved clients',
              child: AppSelect(
                text: savedText,
                dim: savedDim,
                items: [for (final c in _clients) c.name],
                onSelected: _pickClient,
              ),
            ),
            LField(
              label: ' ',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Btn('Save client', onPressed: _saveClient),
                  Btn('Remove', kind: BtnKind.ghost, onPressed: _removeClient),
                ],
              ),
            ),
          ),
          _field('c-name', 'Client or company name', inv.client.name,
              (v) => inv.client.name = v),
          _field('c-email', 'Email', inv.client.email, (v) => inv.client.email = v,
              type: TextInputType.emailAddress),
          _field('c-addr', 'Address', inv.client.address, (v) => inv.client.address = v,
              rows: 2),
        ]),
      ]),
      Fieldset(legend: 'Line items', children: [
        for (var i = 0; i < inv.items.length; i++) _itemRow(inv.items[i], i == 0),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: Btn('Add item', onPressed: () {
            final it = LineItem();
            setState(() {
              inv.items.add(it);
              _focusItemId = it.id;
            });
            _persist();
          }),
        ),
        const SizedBox(height: 12),
        _field('deposit', 'Deposit already paid (${inv.currency})', numStr(inv.deposit),
            (v) => inv.deposit = parseNum(v), type: _numType),
      ]),
      Fieldset(legend: 'Pay by bank transfer', children: [
        _stack([
          _field('b-holder', 'Account name', inv.bank.holder, (v) => inv.bank.holder = v),
          _two(
            _field('b-number', 'Account number', inv.bank.number,
                (v) => inv.bank.number = v, type: TextInputType.number),
            _field('b-bank', 'Bank', inv.bank.bank, (v) => inv.bank.bank = v),
          ),
          _field('notes', 'Notes', inv.notes, (v) => inv.notes = v, rows: 3),
        ]),
      ]),
      Fieldset(legend: 'From', children: [
        _stack([
          _field('f-name', 'Your name', inv.from.name, (v) => inv.from.name = v),
          _two(
            _field('f-email', 'Email', inv.from.email, (v) => inv.from.email = v,
                type: TextInputType.emailAddress),
            _field('f-phone', 'Phone', inv.from.phone, (v) => inv.from.phone = v,
                type: TextInputType.phone),
          ),
        ]),
        _hint('Your details and bank account are remembered for the next invoice.'),
      ]),
      Fieldset(legend: 'Saved invoices', children: [
        if (_history.isEmpty)
          Text('Invoices you save show up here so you can open them again.',
              style: bodyStyle(t.muted))
        else
          for (var i = 0; i < _history.length; i++) _historyRow(_history[i], i),
      ]),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          children[i],
        ],
      ],
    );
  }

  String _dmy(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Widget _stage() {
    final t = Tokens.of(context);
    final missing = <String>[
      if (inv.bank.number.isEmpty) 'account number',
      if (inv.bank.bank.isEmpty) 'bank',
      if (inv.client.name.isEmpty) 'client name',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (missing.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: t.warnBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Still missing: ${missing.join(', ')}. Fill these in before you send the invoice.',
              style: bodyStyle(t.warnInk, size: 13),
            ),
          ),
          const SizedBox(height: 12),
        ],
        InvoicePaper(inv: inv),
      ],
    );
  }

  Widget _header() {
    final t = Tokens.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          Text('Invoice Generator', style: headStyle(t.ink, size: 20)),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Btn('New invoice', kind: BtnKind.ghost, onPressed: _newInvoice),
              Btn('Save invoice', onPressed: _saveInvoice),
              Btn('Copy as text', onPressed: _copyText),
              Btn('Print / Save as PDF', kind: BtnKind.primary, onPressed: _print),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final wide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280 + 32),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 440, child: _controls()),
                              const SizedBox(width: 20),
                              Expanded(child: _stage()),
                            ],
                          )
                        else ...[
                          _controls(),
                          const SizedBox(height: 20),
                          _stage(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 20,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _toastOn ? 1 : 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: t.ink,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _toastText,
                        style: bodyStyle(t.bg, size: 13, height: 1.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
