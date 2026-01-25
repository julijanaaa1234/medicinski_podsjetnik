import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfService {
  /// Minimalni PDF za test (kasnije proširi sadržaj).
  static Future<Uint8List> buildTherapyReport({
    required int periodDays,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Padding(
          padding: const pw.EdgeInsets.all(24),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Evidencija terapije',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Text('Period: zadnjih $periodDays dana'),
              pw.SizedBox(height: 24),
              pw.Text(
                'Ovo je testni PDF. Ovdje kasnije ubaci tablicu terapija po danima.',
              ),
            ],
          ),
        ),
      ),
    );

    return doc.save();
  }
}
