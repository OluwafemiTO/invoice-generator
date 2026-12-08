import 'package:flutter/material.dart';

import '../core/core.dart';
import 'form_styles.dart';

/// Looks like an HTML select; opens a menu.
class AppSelect extends StatelessWidget {
  final String text;
  final List<String> items;
  final ValueChanged<int> onSelected;
  final bool dim;
  const AppSelect({
    super.key,
    required this.text,
    required this.items,
    required this.onSelected,
    this.dim = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return PopupMenuButton<int>(
      tooltip: '',
      enabled: items.isNotEmpty,
      color: p.surface,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (var i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            child: Text(items[i], style: sans(14, c: p.text, height: 1.4)),
          ),
      ],
      child: fieldBox(
        context,
        Row(
          children: [
            Expanded(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: sans(14, c: dim ? p.muted : p.text, height: 1.4),
              ),
            ),
            Icon(Icons.expand_more, size: 18, color: p.muted),
          ],
        ),
      ),
    );
  }
}