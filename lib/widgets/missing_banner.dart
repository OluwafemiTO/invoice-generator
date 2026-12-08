import 'package:flutter/material.dart';

import '../core/core.dart';

/// Yellow warning above the invoice sheet. Shows nothing when [missing] is empty.
class MissingBanner extends StatelessWidget {
  final List<String> missing;
  const MissingBanner({super.key, required this.missing});

  @override
  Widget build(BuildContext context) {
    if (missing.isEmpty) return const SizedBox.shrink();
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: p.warnBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Still missing: ${missing.join(', ')}. Fill these in before you send the invoice.',
          style: sans(13, c: p.warnFg),
        ),
      ),
    );
  }
}