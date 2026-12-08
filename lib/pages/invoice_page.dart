import 'package:flutter/material.dart';

import '../controllers/invoice_controller.dart';
import '../core/core.dart';
import '../data/data.dart';
import '../layout/invoice_header.dart';
import '../sections/bank_section.dart';
import '../sections/client_section.dart';
import '../sections/history_section.dart';
import '../sections/invoice_details_section.dart';
import '../sections/items_section.dart';
import '../sections/sender_section.dart';
import '../widgets/invoice_paper.dart';
import '../widgets/missing_banner.dart';
import '../widgets/status_panels.dart';
import '../widgets/toast.dart';

/// The main screen: form on the left, invoice sheet on the right (stacked on narrow screens).
class InvoicePage extends StatefulWidget {
  final InvoiceRepository repo;
  const InvoicePage({super.key, required this.repo});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  late final InvoiceController _c = InvoiceController(widget.repo);

  @override
  void initState() {
    super.initState();
    _c.load();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _controls() {
    final sections = <Widget>[
      InvoiceDetailsSection(c: _c),
      ClientSection(c: _c),
      ItemsSection(c: _c),
      BankSection(c: _c),
      SenderSection(c: _c),
      HistorySection(c: _c),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          sections[i],
        ],
      ],
    );
  }

  Widget _stage() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MissingBanner(missing: _c.missing),
          InvoicePaper(inv: _c.inv),
        ],
      );

  Widget _content(BuildContext context) {
    final wide = isWide(context);
    return Stack(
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
                    InvoiceHeader(c: _c),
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
        Toast(text: _c.toastText, visible: _c.toastOn),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: context.pal.page,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _c,
            builder: (context, _) {
              if (_c.loading) return const LoadingPanel();
              if (_c.loadError != null) {
                return Center(child: ErrorPanel(message: _c.loadError!, onRetry: _c.load));
              }
              return _content(context);
            },
          ),
        ),
      );
}