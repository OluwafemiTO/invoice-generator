import 'package:flutter/material.dart';

import '../core/core.dart';
import '../widgets/status_panels.dart';

/// Shown for a moment while the app checks whether you are still signed in.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: context.pal.page,
        body: const LoadingPanel(),
      );
}