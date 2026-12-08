import 'package:flutter/material.dart';

import '../core/core.dart';
import 'form_styles.dart';

/// Small grey label above a control.
class LabeledField extends StatelessWidget {
  final String? label;
  final Widget child;
  const LabeledField({super.key, this.label, required this.child});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            Text(label!, style: sans(12, c: context.pal.muted)),
            const SizedBox(height: 4),
          ],
          child,
        ],
      );
}

/// A text field that edits one value of the invoice.
///
/// Give it a key that includes `controller.rev` (and the field's name), for example
/// `ValueKey('${c.rev}-project')`. When a whole invoice is swapped in, `rev` changes,
/// the key changes, and the field is rebuilt with the new text.
///
/// Pass [label] to get the small grey label above it; leave it out for a bare field.
class AppTextField extends StatelessWidget {
  final String initial;
  final ValueChanged<String> onChanged;
  final String? label, hint;
  final TextInputType? type;
  final int rows;
  final bool autofocus;
  const AppTextField({
    super.key,
    required this.initial,
    required this.onChanged,
    this.label,
    this.hint,
    this.type,
    this.rows = 1,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final field = TextFormField(
      initialValue: initial,
      autofocus: autofocus,
      keyboardType: rows > 1 ? TextInputType.multiline : type,
      minLines: rows,
      maxLines: rows > 1 ? null : 1,
      cursorColor: p.accent,
      style: sans(14, c: p.text, height: 1.4, tabular: type == numberInput),
      decoration: inputDecoration(context, hint: hint),
      onChanged: onChanged,
    );
    return label == null ? field : LabeledField(label: label, child: field);
  }
}