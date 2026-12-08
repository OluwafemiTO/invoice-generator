import 'package:flutter/material.dart';

/// At or below this width, side-by-side fields and the invoice sheet's
/// two-column blocks stack into one column.
const narrowBreakpoint = 560.0;

/// Above this width, the form and the invoice sheet sit side by side.
const wideBreakpoint = 900.0;

bool isNarrow(BuildContext c) => MediaQuery.of(c).size.width <= narrowBreakpoint;

bool isWide(BuildContext c) => MediaQuery.of(c).size.width > wideBreakpoint;