import 'package:flutter/material.dart';

import '../core/core.dart';

/// The small message that fades in at the bottom of the screen.
/// Put it as the last child of a Stack that fills the page.
class Toast extends StatelessWidget {
  final String text;
  final bool visible;
  const Toast({super.key, required this.text, required this.visible});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: IgnorePointer(
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: visible ? 1 : 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: p.text,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(text, style: sans(13, c: p.page)),
            ),
          ),
        ),
      ),
    );
  }
}