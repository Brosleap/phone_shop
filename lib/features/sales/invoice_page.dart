import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../data/models.dart';
import '../../providers.dart';

class InvoicePage extends StatefulWidget {
  final Invoice invoice;
  const InvoicePage({super.key, required this.invoice});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  final _boundaryKey = GlobalKey();

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  /// Captures the invoice card as an image. Using an image (instead of
  /// drawing Khmer text with the pdf package) keeps Khmer text shaped correctly.
  Future<Uint8List> _capturePng() async {
    final boundary = _boundaryKey.currentContext!.findRenderObject()
        as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  Future<Uint8List> _buildPdf(PdfPageFormat format) async {
    final png = await _capturePng();
    final doc = pw.Document();
    final img = pw.MemoryImage(png);
    doc.addPage(
      pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(24),
        build: (_) => pw.Align(
          alignment: pw.Alignment.topCenter,
          child: pw.Image(img, fit: pw.BoxFit.contain),
        ),
      ),
    );
    return doc.save();
  }

  Future<void> _print() async {
    await Printing.layoutPdf(
      name: widget.invoice.number,
      onLayout: _buildPdf,
    );
  }

  Future<void> _share() async {
    final bytes = await _buildPdf(PdfPageFormat.a5);
    await Printing.sharePdf(
      bytes: bytes,
      filename: '${widget.invoice.number}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final inv = widget.invoice;

    return Scaffold(
      appBar: AppBar(title: const Text('វិក្កយបត្រ')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            // The invoice is always white with black text, so it prints
            // the same in light mode and dark mode.
            child: RepaintBoundary(
              key: _boundaryKey,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(20),
                child: DefaultTextStyle(
                  style: const TextStyle(color: Colors.black, fontSize: 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('PHONE SHOP',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      const Text('វិក្កយបត្រលក់',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14)),
                      const Divider(height: 24, color: Colors.black54),
                      Text('លេខ: ${inv.number}'),
                      Text('កាលបរិច្ឆេទ: ${_fmtDate(inv.createdAt)}'),
                      if (inv.cashier.isNotEmpty)
                        Text('អ្នកគិតលុយ: ${inv.cashier}'),
                      if (inv.customerName.isNotEmpty)
                        Text('អតិថិជន: ${inv.customerName}'),
                      const Divider(height: 24, color: Colors.black54),
                      Table(
                        columnWidths: const {
                          0: FlexColumnWidth(3),
                          1: FixedColumnWidth(36),
                          2: FixedColumnWidth(66),
                          3: FixedColumnWidth(72),
                        },
                        children: [
                          const TableRow(children: [
                            Text('ទំនិញ',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('ចំនួន',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('តម្លៃ',
                                textAlign: TextAlign.right,
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('សរុប',
                                textAlign: TextAlign.right,
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ]),
                          for (final i in inv.items)
                            TableRow(children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(i.name),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text('${i.qty}',
                                    textAlign: TextAlign.center),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(money(i.price),
                                    textAlign: TextAlign.right),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(money(i.total),
                                    textAlign: TextAlign.right),
                              ),
                            ]),
                        ],
                      ),
                      const Divider(height: 24, color: Colors.black54),
                      _line('សរុបរង', money(inv.subtotal)),
                      if (inv.discount > 0)
                        _line('បញ្ចុះតម្លៃ', '-${money(inv.discount)}'),
                      const SizedBox(height: 6),
                      _line('សរុបត្រូវបង់', money(inv.total), bold: true),
                      const Divider(height: 24, color: Colors.black54),
                      const Text('អរគុណសម្រាប់ការទិញ!',
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _share,
                  icon: const Icon(Icons.share),
                  label: const Text('ចែករំលែក PDF'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _print,
                  icon: const Icon(Icons.print),
                  label: const Text('បោះពុម្ព'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 17 : 13,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }
}
