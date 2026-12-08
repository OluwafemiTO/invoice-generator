import 'package:flutter/material.dart';

import '../core/core.dart';

enum AppButtonStyle { normal, ghost, primary }

/// 6px radius, 1px border, 13px label.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final AppButtonStyle style;
  final String? semanticLabel;
  const AppButton(this.label,
      {super.key,
      required this.onPressed,
      this.style = AppButtonStyle.normal,
      this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final primary = style == AppButtonStyle.primary;
    final bg = primary
        ? p.accent
        : style == AppButtonStyle.ghost
            ? Colors.transparent
            : p.surface;
    final fg = primary ? p.accentFg : p.text;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: bg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: primary ? p.accent : p.line),
        ),
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(label, style: sans(13, c: fg, w: FontWeight.w500, height: 1)),
          ),
        ),
      ),
    );
  }
}