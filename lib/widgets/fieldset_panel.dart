import 'package:flutter/material.dart';

import '../core/core.dart';

/// A bordered panel with its title sitting on the top edge, like an HTML fieldset.
class FieldsetPanel extends StatelessWidget {
  final String legend;
  final List<Widget> children;
  const FieldsetPanel({super.key, required this.legend, required this.children});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border.all(color: p.line),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
        Positioned(
          left: 10,
          top: 0,
          child: Container(
            color: p.surface,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              legend.toUpperCase(),
              style: grotesk(13, c: p.muted, height: 1.5, ls: 0.52),
            ),
          ),
        ),
      ],
    );
  }
}