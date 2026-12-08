import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/format.dart';
import '../models/invoice.dart';

const _accent = PdfColor.fromInt(0xFF0B6E6E);
const _muted = PdfColor.fromInt(0xFF6B7785);

/// Opens the print / save-as-PDF dialog for [inv].
Future<void> printInvoicePdf(Invoice inv) =>
    Printing.layoutPdf(name: inv.number, onLayout: (_) => buildInvoicePdf(inv));

/// Builds the A4 invoice PDF.
///
/// The built-in PDF fonts cannot draw the Naira sign, so this downloads Noto Sans
/// the first time. If that fails (offline), it falls back to the built-in font and
/// writes "NGN 1,000.00" instead of the symbol, so the PDF still comes out right.
Future<Uint8List> buildInvoicePdf(Invoice inv) async {
  pw.Font? regular;
  pw.Font? bold;
  var unicode = true;
  try {
    regular = await PdfGoogleFonts.notoSansRegular();
    bold = await PdfGoogleFonts.notoSansBold();
  } catch (_) {
    unicode = false;
  }

  String m(double n) => money(n, inv.currency, unicode: unicode);

  pw.TextStyle t(double size, {bool b = false, PdfColor? c}) => pw.TextStyle(
        fontSize: size,
        fontWeight: b ? pw.FontWeight.bold : pw.FontWeight.normal,
        color: c,
      );

  pw.Widget label(String s) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3),
        child: pw.Text(s.toUpperCase(), style: t(8, b: true, c: _muted)),
      );

  pw.Widget cell(String s, {bool right = false, bool b = false, double size = 10}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        child: pw.Text(s,
            textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
            style: t(size, b: b)),
      );

  pw.Widget totalRow(String a, String b, {bool strong = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(a, style: t(strong ? 12 : 10, b: strong)),
            pw.Text(b, style: t(strong ? 12 : 10, b: strong)),
          ],
        ),
      );

  pw.Widget bankRow(String a, String b) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.SizedBox(width: 72, child: pw.Text(a, style: t(9.5, c: _muted))),
          pw.Expanded(child: pw.Text(b.isEmpty ? '-' : b, style: t(9.5, b: true))),
        ]),
      );

  final rows = inv.filledItems;

  final doc = pw.Document(
    title: inv.number,
    author: inv.from.name,
    theme: unicode ? pw.ThemeData.withFont(base: regular!, bold: bold!) : null,
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (ctx) => [
        pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 18),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _accent, width: 3)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text('INVOICE', style: t(30, b: true, c: _accent)),
                pw.SizedBox(height: 4),
                pw.Text(inv.number, style: t(11, b: true)),
              ]),
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                pw.Text('Issued: ${fmtDate(inv.issue)}', style: t(9.5)),
                pw.Text('Due: ${fmtDate(inv.due)}', style: t(9.5)),
                pw.Text('Currency: ${inv.currency}', style: t(9.5)),
              ]),
            ],
          ),
        ),
        pw.SizedBox(height: 18),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              label('From'),
              pw.Text(inv.from.name, style: t(11, b: true)),
              if (inv.from.email.isNotEmpty) pw.Text(inv.from.email, style: t(9.5)),
              if (inv.from.phone.isNotEmpty) pw.Text(inv.from.phone, style: t(9.5)),
            ]),
          ),
          pw.SizedBox(width: 20),
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              label('Billed to'),
              pw.Text(inv.client.name, style: t(11, b: true)),
              if (inv.client.address.isNotEmpty)
                pw.Text(inv.client.address, style: t(9.5)),
              if (inv.client.email.isNotEmpty) pw.Text(inv.client.email, style: t(9.5)),
            ]),
          ),
        ]),
        if (inv.project.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          label('Project'),
          pw.Text(inv.project, style: t(11, b: true)),
        ],
        pw.SizedBox(height: 16),
        pw.Table(
          columnWidths: {
            0: const pw.FlexColumnWidth(5),
            1: const pw.FixedColumnWidth(36),
            2: const pw.FixedColumnWidth(92),
            3: const pw.FixedColumnWidth(92),
          },
          border: const pw.TableBorder(
            horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
            bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
          ),
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey500, width: 0.8)),
              ),
              children: [
                cell('DESCRIPTION', b: true, size: 8),
                cell('QTY', right: true, b: true, size: 8),
                cell('RATE', right: true, b: true, size: 8),
                cell('AMOUNT', right: true, b: true, size: 8),
              ],
            ),
            for (final i in rows)
              pw.TableRow(children: [
                cell(i.desc),
                cell(numStr(i.qty), right: true),
                cell(m(i.rate), right: true),
                cell(m(i.amount), right: true),
              ]),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.SizedBox(
            width: 240,
            child: pw.Column(children: [
              totalRow('Subtotal', m(inv.subtotal)),
              if (inv.depositApplied > 0)
                totalRow('Deposit received', '-${m(inv.depositApplied)}'),
              pw.Divider(color: PdfColors.grey800, thickness: 1.2),
              totalRow('Amount due', m(inv.balance), strong: true),
            ]),
          ),
        ),
        pw.SizedBox(height: 24),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF3F6F8)),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                label('Pay by bank transfer'),
                bankRow('Account name', inv.bank.holder),
                bankRow('Account no.', inv.bank.number),
                bankRow('Bank', inv.bank.bank),
                bankRow('Reference', inv.number),
              ]),
            ),
          ),
          pw.SizedBox(width: 20),
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              label('Notes'),
              pw.Text(inv.notes, style: t(9.5)),
            ]),
          ),
        ]),
        pw.SizedBox(height: 26),
        pw.Divider(color: PdfColors.grey300, thickness: 0.5),
        pw.Text('Thank you for your business.', style: t(9, c: _muted)),
      ],
    ),
  );

  return doc.save();
}