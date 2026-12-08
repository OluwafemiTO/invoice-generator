import 'package:intl/intl.dart';

/// 7 Dec 2026
String fmtDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

/// 07/12/2026, the form's date boxes
String fmtDmy(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

/// 2026-12-07, how dates are saved
String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Formats an amount. Pass unicode: false when the font cannot draw the Naira sign.
String money(double n, String currency, {bool unicode = true}) {
  final ngn = currency == 'NGN';
  final symbol = unicode ? (ngn ? '₦' : r'$') : (ngn ? 'NGN ' : 'USD ');
  return NumberFormat.currency(locale: 'en_US', symbol: symbol, decimalDigits: 2)
      .format(n);
}

/// 5 instead of 5.0, but keeps 2.5 as it is.
String numStr(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// Reads "1,500.50" as 1500.5. Anything unreadable becomes 0.
double parseNum(String s) => double.tryParse(s.replaceAll(',', '')) ?? 0;