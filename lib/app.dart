import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/core.dart';

const appTitle = 'Invoice Generator';

class App extends StatelessWidget {
  final GoRouter router;
  const App({super.key, required this.router});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: appTitle,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        routerConfig: router,
      );
}