import 'package:flutter/material.dart';

import '../core/core.dart';

/// The number keyboard used for qty, rate and deposit fields.
const numberInput = TextInputType.numberWithOptions(decimal: true);

/// Border, fill and padding shared by every text field.
InputDecoration inputDecoration(BuildContext context, {String? hint, String? label}) {
  final p = context.pal;
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: p.surface,
    hintText: hint,
    labelText: label,
    hintStyle: sans(14, c: p.muted, height: 1.4),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    border: border(p.line, 1),
    enabledBorder: border(p.line, 1),
    focusedBorder: border(p.accent, 2),
  );
}

/// A bordered box that looks like a text field. Used by the select and the date box.
Widget fieldBox(BuildContext context, Widget child) {
  final p = context.pal;
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    decoration: BoxDecoration(
      color: p.surface,
      border: Border.all(color: p.line),
      borderRadius: BorderRadius.circular(6),
    ),
    child: child,
  );
}

// ---- form layout helpers (they replace _stack, _two and _hint) ----------

/// Children separated by a 10px gap.
Widget formStack(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          children[i],
        ],
      ],
    );

/// Two fields side by side, stacked on a narrow screen.
Widget formRow(BuildContext c, Widget a, Widget b) => isNarrow(c)
    ? Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [a, const SizedBox(height: 10), b],
      )
    : Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Expanded(child: a), const SizedBox(width: 10), Expanded(child: b)],
      );

/// Small grey help text under a group of fields.
Widget formHint(BuildContext c, String text) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(text, style: sans(12, c: c.pal.muted)),
    );