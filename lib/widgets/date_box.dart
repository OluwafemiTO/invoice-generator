import 'package:flutter/material.dart';

import '../core/core.dart';
import 'form_styles.dart';

/// Looks like an HTML date input; opens the date picker.
/// Shows [value] as dd/MM/yyyy and calls [onChanged] with the picked date.
class DateBox extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  const DateBox({super.key, required this.value, required this.onChanged});

  Future<void> _pick(BuildContext context) async {
    final d = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) onChanged(d);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => _pick(context),
      child: fieldBox(
        context,
        Row(
          children: [
            Expanded(
              child: Text(fmtDmy(value),
                  style: sans(14, c: p.text, height: 1.4, tabular: true)),
            ),
            Icon(Icons.calendar_today_outlined, size: 16, color: p.muted),
          ],
        ),
      ),
    );
  }
}