import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/invoice.dart';

/// Membuat dokumen PDF nota dan memunculkan dialog Print bawaan OS.
Future<void> generateAndPrintReceipt(InvoiceDraft invoice) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat(
        80 * PdfPageFormat.mm,   // lebar 80mm (kertas thermal standar)
        double.infinity,         // tinggi menyesuaikan konten
        marginAll: 6 * PdfPageFormat.mm,
      ),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            // ── HEADER ──────────────────────────────────────
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(vertical: 10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(width: 1.5),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(
                children: [
                  pw.Text(
                    'BENGKEL ASIA MOTOR',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'Jl. Raya Otomotif No. 123',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    'Telp: 0812-3456-7890',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),

            // ── INFO TRANSAKSI ──────────────────────────────
            _infoRow('No. Nota', invoice.id),
            _infoRow(
              'Tanggal',
              '${invoice.date.day.toString().padLeft(2, '0')}/'
              '${invoice.date.month.toString().padLeft(2, '0')}/'
              '${invoice.date.year}  '
              '${invoice.date.hour.toString().padLeft(2, '0')}:'
              '${invoice.date.minute.toString().padLeft(2, '0')}',
            ),
            _infoRow('Pelanggan', invoice.customerName),
            _infoRow('Kendaraan', invoice.carModel),
            _infoRow('Mekanik', invoice.mechanicName),
            pw.SizedBox(height: 6),
            _dottedDivider(),
            pw.SizedBox(height: 6),

            // ── SUKU CADANG ─────────────────────────────────
            if (invoice.items.isNotEmpty) ...[
              pw.Container(
                width: double.infinity,
                child: pw.Text(
                  'SUKU CADANG',
                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 4),
              // Header tabel
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 3),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(width: 0.5),
                    top: pw.BorderSide(width: 0.5),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Text('Item', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.SizedBox(
                      width: 22,
                      child: pw.Text('Qty', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text('Harga', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text('Subtotal', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
                    ),
                  ],
                ),
              ),
              ...invoice.items.map((item) {
                final p = item.price ?? 0;
                final q = item.qty ?? 0;
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text(item.name ?? '-', style: const pw.TextStyle(fontSize: 7)),
                      ),
                      pw.SizedBox(
                        width: 22,
                        child: pw.Text('$q', style: const pw.TextStyle(fontSize: 7), textAlign: pw.TextAlign.center),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(_fmtRp(p), style: const pw.TextStyle(fontSize: 7), textAlign: pw.TextAlign.right),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(_fmtRp(p * q), style: const pw.TextStyle(fontSize: 7), textAlign: pw.TextAlign.right),
                      ),
                    ],
                  ),
                );
              }),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('Subtotal Suku Cadang: ', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
                  pw.Text(_fmtRp(invoice.totalItemsPrice), style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 6),
            ],

            // ── JASA SERVIS ─────────────────────────────────
            if (invoice.services.isNotEmpty) ...[
              pw.Container(
                width: double.infinity,
                child: pw.Text(
                  'JASA SERVIS',
                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 3),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(width: 0.5),
                    top: pw.BorderSide(width: 0.5),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Text('Nama Jasa', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.SizedBox(
                      width: 60,
                      child: pw.Text('Biaya', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
                    ),
                  ],
                ),
              ),
              ...invoice.services.map((srv) {
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Text(srv.name ?? '-', style: const pw.TextStyle(fontSize: 7)),
                      ),
                      pw.SizedBox(
                        width: 60,
                        child: pw.Text(_fmtRp(srv.price ?? 0), style: const pw.TextStyle(fontSize: 7), textAlign: pw.TextAlign.right),
                      ),
                    ],
                  ),
                );
              }),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('Subtotal Jasa: ', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
                  pw.Text(_fmtRp(invoice.totalServicesPrice), style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 6),
            ],

            // ── GRAND TOTAL ─────────────────────────────────
            _dottedDivider(),
            pw.SizedBox(height: 6),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(width: 1.5),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('GRAND TOTAL', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text(_fmtRp(invoice.totalPrice), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ),
            pw.SizedBox(height: 10),

            // ── STATUS ──────────────────────────────────────
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(vertical: 5),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey200,
                borderRadius: pw.BorderRadius.circular(3),
              ),
              child: pw.Center(
                child: pw.Text(
                  invoice.isPaid ? '✓  LUNAS  ✓' : 'BELUM LUNAS',
                  style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
              ),
            ),
            pw.SizedBox(height: 12),

            // ── FOOTER ──────────────────────────────────────
            pw.Text(
              '✦  TERIMA KASIH  ✦',
              style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, letterSpacing: 1.2),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Suku cadang asli, servis bergaransi.',
              style: const pw.TextStyle(fontSize: 7),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Simpan nota ini sebagai bukti pembayaran.',
              style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey600),
            ),
          ],
        );
      },
    ),
  );

  // Tampilkan dialog Print/Preview bawaan OS
  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
    name: 'Nota_${invoice.id}',
  );
}

// ── Helper Widgets ────────────────────────────────────────────────

pw.Widget _infoRow(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 1),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 55,
          child: pw.Text(label, style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
        ),
        pw.Text(' : ', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
        pw.Expanded(
          child: pw.Text(value, style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
        ),
      ],
    ),
  );
}

pw.Widget _dottedDivider() {
  return pw.Container(
    width: double.infinity,
    child: pw.Text(
      '- ' * 30,
      style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey400),
      maxLines: 1,
    ),
  );
}

String _fmtRp(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  int count = 0;
  for (int i = s.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 == 0) buf.write('.');
    buf.write(s[i]);
    count++;
  }
  return 'Rp ${buf.toString().split('').reversed.join()}';
}
