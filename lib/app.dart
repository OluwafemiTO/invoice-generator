import 'package:flutter/material.dart';

import 'core/core.dart';
import 'data/data.dart';
import 'pages/invoice_page.dart';

const appTitle = 'Invoice Generator';

class App extends StatelessWidget {
  final InvoiceRepository repo;
  const App({super.key, required this.repo});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: appTitle,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: InvoicePage(repo: repo),
      );
}