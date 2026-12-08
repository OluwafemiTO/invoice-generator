import 'package:flutter/material.dart';

import 'app.dart';
import 'data/data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await InvoiceRepository.open();
  runApp(App(repo: repo));
}