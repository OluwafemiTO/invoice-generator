import 'package:flutter/material.dart';

import 'invoice_screen.dart';
import 'storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.open();
  runApp(InvoiceApp(store: store));
}

class InvoiceApp extends StatelessWidget {
  const InvoiceApp({super.key, required this.store});

  final Store store;

  ThemeData _theme(Brightness b) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B6E6E),
          brightness: b,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Invoice Generator',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: InvoiceScreen(store: store),
    );
  }
}
