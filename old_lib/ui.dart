import 'package:flutter/material.dart';

import 'theme.dart';

enum BtnKind { normal, ghost, primary }

/// Same look as the HTML buttons: 6px radius, 1px border, 13px label.
class Btn extends StatelessWidget {
  const Btn(
    this.label, {
    super.key,
    required this.onPressed,
    this.kind = BtnKind.normal,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onPressed;
  final BtnKind kind;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final primary = kind == BtnKind.primary;
    final bg = primary
        ? t.accent
        : kind == BtnKind.ghost
            ? Colors.transparent
            : t.panel;
    final fg = primary ? t.accentInk : t.ink;
    final radius = BorderRadius.circular(6);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: bg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: primary ? t.accent : t.line),
        ),
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              label,
              style: bodyStyle(fg, size: 13, weight: FontWeight.w500, height: 1),
            ),
          ),
        ),
      ),
    );
  }
}

/// A bordered panel with its title sitting on the top edge, like an HTML fieldset.
class Fieldset extends StatelessWidget {
  const Fieldset({super.key, required this.legend, required this.children});

  final String legend;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          decoration: BoxDecoration(
            color: t.panel,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
        Positioned(
          left: 10,
          top: 0,
          child: Container(
            color: t.panel,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              legend.toUpperCase(),
              style: headStyle(t.muted, size: 13, height: 1.5, letterSpacing: 0.52),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small grey label above a control.
class LField extends StatelessWidget {
  const LField({super.key, this.label, required this.child});

  final String? label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: bodyStyle(t.muted, size: 12)),
          const SizedBox(height: 4),
        ],
        child,
      ],
    );
  }
}

InputDecoration appInput(Tokens t, {String? hint}) {
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: t.panel,
    hintText: hint,
    hintStyle: bodyStyle(t.muted, size: 14, height: 1.4),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    border: border(t.line, 1),
    enabledBorder: border(t.line, 1),
    focusedBorder: border(t.accent, 2),
  );
}

Widget _box(Tokens t, Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: t.panel,
        border: Border.all(color: t.line),
        borderRadius: BorderRadius.circular(6),
      ),
      child: child,
    );

/// Looks like the HTML select; opens a menu.
class AppSelect extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.text,
    required this.items,
    required this.onSelected,
    this.dim = false,
  });

  final String text;
  final List<String> items;
  final ValueChanged<int> onSelected;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return PopupMenuButton<int>(
      tooltip: '',
      enabled: items.isNotEmpty,
      color: t.panel,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (var i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            child: Text(items[i], style: bodyStyle(t.ink, size: 14, height: 1.4)),
          ),
      ],
      child: _box(
        t,
        Row(
          children: [
            Expanded(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: bodyStyle(dim ? t.muted : t.ink, size: 14, height: 1.4),
              ),
            ),
            Icon(Icons.expand_more, size: 18, color: t.muted),
          ],
        ),
      ),
    );
  }
}

/// Looks like the HTML date input; opens the date picker.
class DateBox extends StatelessWidget {
  const DateBox({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: _box(
        t,
        Row(
          children: [
            Expanded(
              child: Text(text, style: bodyStyle(t.ink, size: 14, height: 1.4, tabular: true)),
            ),
            Icon(Icons.calendar_today_outlined, size: 16, color: t.muted),
          ],
        ),
      ),
    );
  }
}
