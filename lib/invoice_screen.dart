import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import 'invoice_paper.dart';
import 'models.dart';
import 'pdf_builder.dart';
import 'storage.dart';

const _numType = TextInputType.numberWithOptions(decimal: true);

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key, required this.store});

  final Store store;

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  late Invoice inv;

  /// Bumped when a whole invoice is swapped in (new, opened, client picked),
  /// so every text field is rebuilt with the new values.
  int _rev = 0;

  @override
  void initState() {
    super.initState();
    inv = widget.store.loadDraft() ?? Invoice.sample(widget.store.nextNumber());
  }

  void _persist() => widget.store.saveDraft(inv);

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---- actions ----------------------------------------------------------

  Future<void> _saveInvoice() async {
    final history = widget.store.loadHistory();
    final rec = inv.clone();
    final i = history.indexWhere((x) => x.number == inv.number);
    if (i >= 0) {
      history[i] = rec;
    } else {
      history.insert(0, rec);
    }
    await widget.store.saveHistory(history);
    // Using the suggested number moves the counter on, so the next one is +1.
    if (inv.number == widget.store.nextNumber()) await widget.store.bumpSeq();
    _snack('Saved ${inv.number}');
  }

  void _newInvoice() {
    setState(() {
      inv = Invoice.blankFrom(inv, widget.store.nextNumber());
      _rev++;
    });
    _persist();
    _snack('New invoice ${inv.number}');
  }

  Future<void> _sharePdf() async {
    try {
      final bytes = await buildInvoicePdf(inv);
      await Printing.sharePdf(bytes: bytes, filename: '${inv.number}.pdf');
    } catch (e) {
      _snack('Could not create the PDF: $e');
    }
  }

  Future<void> _print() async {
    try {
      await Printing.layoutPdf(
        name: inv.number,
        onLayout: (_) => buildInvoicePdf(inv),
      );
    } catch (e) {
      _snack('Could not print: $e');
    }
  }

  Future<void> _copyText() async {
    await Clipboard.setData(ClipboardData(text: invoiceSummary(inv)));
    _snack('Copied');
  }

  Future<void> _saveClient() async {
    final name = inv.client.name.trim();
    if (name.isEmpty) {
      _snack('Enter a client name first');
      return;
    }
    final list = widget.store.loadClients();
    final i = list.indexWhere((c) => c.name.toLowerCase() == name.toLowerCase());
    final rec = Client(
      name: name,
      email: inv.client.email,
      address: inv.client.address,
    );
    if (i >= 0) {
      list[i] = rec;
    } else {
      list.add(rec);
    }
    await widget.store.saveClients(list);
    _snack('Client saved');
  }

  Future<void> _clientsSheet() async {
    final list = widget.store.loadClients();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          if (list.isEmpty) {
            return const Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Text('No saved clients yet. Fill in a client and tap Save client.'),
            );
          }
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.6),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final c in list)
                  ListTile(
                    title: Text(c.name),
                    subtitle: Text(c.email),
                    onTap: () {
                      setState(() {
                        inv.client = c.copy();
                        _rev++;
                      });
                      _persist();
                      Navigator.pop(ctx);
                    },
                    trailing: IconButton(
                      tooltip: 'Remove ${c.name}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        list.remove(c);
                        widget.store.saveClients(list);
                        setSheet(() {});
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _historySheet() async {
    final list = widget.store.loadHistory();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          if (list.isEmpty) {
            return const Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Text('Invoices you save show up here so you can open them again.'),
            );
          }
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.6),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final h in list)
                  ListTile(
                    title: Text('${h.number}  ${h.client.name}'),
                    subtitle: Text('${fmtDate(h.issue)} · ${money(h.balance, h.currency)}'),
                    onTap: () {
                      setState(() {
                        inv = h.clone();
                        _rev++;
                      });
                      _persist();
                      Navigator.pop(ctx);
                    },
                    trailing: IconButton(
                      tooltip: 'Delete ${h.number}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        list.remove(h);
                        widget.store.saveHistory(list);
                        setSheet(() {});
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---- form pieces --------------------------------------------------------

  Widget _field(
    String id,
    String label,
    String initial,
    ValueChanged<String> onChanged, {
    TextInputType? type,
    int maxLines = 1,
  }) {
    return TextFormField(
      key: ValueKey('$_rev-$id'),
      initialValue: initial,
      keyboardType: maxLines > 1 ? TextInputType.multiline : type,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: (v) {
        setState(() => onChanged(v));
        _persist();
      },
    );
  }

  Widget _dateField(String label, DateTime value, ValueChanged<DateTime> onPick) {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (d != null) {
          setState(() => onPick(d));
          _persist();
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        child: Text(fmtDate(value)),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              children[i],
            ],
          ],
        ),
      ),
    );
  }

  Widget _itemRow(LineItem it) {
    final k = '$_rev-i${it.id}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          _field('$k-d', 'Description', it.desc, (v) => it.desc = v, maxLines: 2),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _field('$k-q', 'Qty', numStr(it.qty),
                    (v) => it.qty = parseNum(v), type: _numType),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _field('$k-r', 'Rate', it.rate == 0 ? '' : numStr(it.rate),
                    (v) => it.rate = parseNum(v), type: _numType),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Text(
                  money(it.amount, inv.currency),
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: 'Remove item',
                icon: const Icon(Icons.close),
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

  Widget? _warning() {
    final missing = <String>[
      if (inv.bank.number.isEmpty) 'account number',
      if (inv.bank.bank.isEmpty) 'bank',
      if (inv.client.name.isEmpty) 'client name',
    ];
    if (missing.isEmpty) return null;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          'Still missing: ${missing.join(', ')}. Fill these in before you send the invoice.',
          style: TextStyle(color: scheme.onTertiaryContainer),
        ),
      ),
    );
  }

  Widget _form() {
    final warn = _warning();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (warn != null) ...[warn, const SizedBox(height: 12)],
        _section('Invoice', [
          _field('number', 'Invoice number', inv.number, (v) => inv.number = v),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'NGN', label: Text('NGN  ₦')),
              ButtonSegment(value: 'USD', label: Text('USD  \$')),
            ],
            selected: {inv.currency},
            onSelectionChanged: (s) {
              setState(() => inv.currency = s.first);
              _persist();
            },
          ),
          Row(children: [
            Expanded(child: _dateField('Issue date', inv.issue, (d) => inv.issue = d)),
            const SizedBox(width: 8),
            Expanded(child: _dateField('Due date', inv.due, (d) => inv.due = d)),
          ]),
          _field('project', 'Project', inv.project, (v) => inv.project = v),
          Text(
            'The number counts up by itself (INV-year-001, 002, ...) each time you save an invoice that uses the suggested number.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ]),
        const SizedBox(height: 12),
        _section('Client', [
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _clientsSheet,
                icon: const Icon(Icons.people_outline),
                label: const Text('Saved clients'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _saveClient,
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Save client'),
              ),
            ),
          ]),
          _field('c-name', 'Client or company name', inv.client.name, (v) => inv.client.name = v),
          _field('c-email', 'Email', inv.client.email, (v) => inv.client.email = v,
              type: TextInputType.emailAddress),
          _field('c-addr', 'Address', inv.client.address, (v) => inv.client.address = v,
              maxLines: 2),
        ]),
        const SizedBox(height: 12),
        _section('Line items', [
          Column(children: [for (final it in inv.items) _itemRow(it)]),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() => inv.items.add(LineItem()));
                _persist();
              },
              icon: const Icon(Icons.add),
              label: const Text('Add item'),
            ),
          ),
          _field('deposit', 'Deposit already paid (${inv.currency})',
              inv.deposit == 0 ? '' : numStr(inv.deposit),
              (v) => inv.deposit = parseNum(v), type: _numType),
        ]),
        const SizedBox(height: 12),
        _section('Pay by bank transfer', [
          _field('b-holder', 'Account name', inv.bank.holder, (v) => inv.bank.holder = v),
          Row(children: [
            Expanded(
              child: _field('b-number', 'Account number', inv.bank.number,
                  (v) => inv.bank.number = v, type: TextInputType.number),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _field('b-bank', 'Bank', inv.bank.bank, (v) => inv.bank.bank = v),
            ),
          ]),
          _field('notes', 'Notes', inv.notes, (v) => inv.notes = v, maxLines: 3),
        ]),
        const SizedBox(height: 12),
        _section('From', [
          _field('f-name', 'Your name', inv.from.name, (v) => inv.from.name = v),
          Row(children: [
            Expanded(
              child: _field('f-email', 'Email', inv.from.email, (v) => inv.from.email = v,
                  type: TextInputType.emailAddress),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _field('f-phone', 'Phone', inv.from.phone, (v) => inv.from.phone = v,
                  type: TextInputType.phone),
            ),
          ]),
          Text(
            'Your details and bank account carry over to each new invoice.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ]),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _preview() {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: InvoicePaper(inv: inv),
          ),
        ),
      ),
    );
  }

  List<Widget> _actions() => [
        IconButton(
          tooltip: 'Save invoice',
          icon: const Icon(Icons.save_outlined),
          onPressed: _saveInvoice,
        ),
        IconButton(
          tooltip: 'Share PDF',
          icon: const Icon(Icons.picture_as_pdf_outlined),
          onPressed: _sharePdf,
        ),
        PopupMenuButton<String>(
          tooltip: 'More',
          onSelected: (v) {
            switch (v) {
              case 'new':
                _newInvoice();
              case 'history':
                _historySheet();
              case 'copy':
                _copyText();
              case 'print':
                _print();
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'new', child: Text('New invoice')),
            PopupMenuItem(value: 'history', child: Text('Saved invoices')),
            PopupMenuItem(value: 'copy', child: Text('Copy as text')),
            PopupMenuItem(value: 'print', child: Text('Print')),
          ],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 980;
      if (wide) {
        return Scaffold(
          appBar: AppBar(title: const Text('Invoice Generator'), actions: _actions()),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 460, child: _form()),
              const VerticalDivider(width: 1),
              Expanded(child: _preview()),
            ],
          ),
        );
      }
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Invoice Generator'),
            actions: _actions(),
            bottom: const TabBar(tabs: [Tab(text: 'Edit'), Tab(text: 'Preview')]),
          ),
          body: TabBarView(children: [_form(), _preview()]),
        ),
      );
    });
  }
}
