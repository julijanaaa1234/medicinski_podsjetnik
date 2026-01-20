import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../storage/storage_service.dart';

class PdfService {
  /// Generira PDF evidenciju terapije + raspoloženje (ako postoji).
  /// - Kronološki (od najstarijeg prema najnovijem)
  /// - Uključuje samo dane koji imaju terapiju
  /// - Raspoloženje se prikazuje samo ako postoji i nije prazno
  static Future<Uint8List> buildTherapyReport({
    required int periodDays, // 7 / 14 / 30
  }) async {
    final storage = StorageService();

    final now = DateTime.now();
    final from = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: periodDays - 1));

    // Skupi dane (kronološki) ali samo one koji imaju terapiju
    final days = <DateTime>[];
    for (int i = 0; i < periodDays; i++) {
      final d = DateTime(
        from.year,
        from.month,
        from.day,
      ).add(Duration(days: i));
      final therapy = storage.therapyForDate(d);
      if (therapy.isNotEmpty) days.add(d);
    }

    if (days.isEmpty) {
      throw StateError('Nema podataka za odabrani period.');
    }

    final doc = pw.Document();

    final userName = storage.userName;
    final userAge = storage.userAge;
    final flames = storage.flames;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 32, 32, 40),
        build: (context) {
          return [
            _header(userName: userName, userAge: userAge),
            pw.SizedBox(height: 16),

            // Kronološki: od najstarijeg prema najnovijem
            ...days.map((date) {
              final therapy = storage.therapyForDate(date);
              final completion = storage.therapyCompletionForDate(date);

              final mood = storage.moodForDate(date); // može biti null

              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.grey100,
                      borderRadius: pw.BorderRadius.circular(8),
                      border: pw.Border.all(color: PdfColors.grey300),
                    ),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              _formatDateHR(date),
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              'Status dana: ${_completionLabel(completion)}',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                        _dayStatusChip(completion),
                      ],
                    ),
                  ),

                  pw.SizedBox(height: 10),

                  _therapyTable(therapy),

                  // Raspoloženje – samo ako postoji i nije prazno
                  if (mood != null) ...[
                    if (((mood['emoji'] ?? '').toString().trim().isNotEmpty) ||
                        ((mood['label'] ?? '').toString().trim().isNotEmpty) ||
                        ((mood['note'] ?? '')
                            .toString()
                            .trim()
                            .isNotEmpty)) ...[
                      pw.SizedBox(height: 8),
                      _moodBlock(mood),
                    ],
                  ],

                  pw.SizedBox(height: 16),
                ],
              );
            }),

            pw.Divider(),
            pw.SizedBox(height: 8),

            pw.Text(
              'Motivacija (vatrice): 🔥 $flames',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              'Vatrice se povećavaju za svaki dan u kojem je terapija u potpunosti uzeta. '
              'Dva uzastopna dana nepotpune terapije resetiraju broj vatrica.',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ];
        },
      ),
    );

    return doc.save();
  }

  // ---------------- UI BLOKOVI ----------------

  static pw.Widget _header({required String userName, required int userAge}) {
    final now = DateTime.now();
    final generated = _formatDateHR(now);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Medicinska evidencija terapije',
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Ime / nadimak: $userName',
          style: const pw.TextStyle(fontSize: 12),
        ),
        pw.Text('Dob: $userAge', style: const pw.TextStyle(fontSize: 12)),
        pw.Text(
          'Datum generiranja: $generated',
          style: const pw.TextStyle(fontSize: 12),
        ),
        pw.SizedBox(height: 10),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey50,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: PdfColors.grey300),
          ),
          child: pw.Text(
            'Ova dokumentacija nije liječnički nalaz niti zamjena za medicinsku dokumentaciju. '
            'Sadrži evidenciju uzimanja terapije na temelju korisnikovih unosa u aplikaciji.',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
          ),
        ),
      ],
    );
  }

  static pw.Widget _therapyTable(List<Map<String, dynamic>> items) {
    // Sort po vremenu (ako je HH:mm)
    final sorted = [...items];
    sorted.sort(
      (a, b) =>
          (a['time'] ?? '').toString().compareTo((b['time'] ?? '').toString()),
    );

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FixedColumnWidth(60),
        1: const pw.FlexColumnWidth(),
        2: const pw.FixedColumnWidth(90),
        3: const pw.FixedColumnWidth(80),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _cellHeader('Vrijeme'),
            _cellHeader('Lijek'),
            _cellHeader('Doza'),
            _cellHeader('Status'),
          ],
        ),
        ...sorted.map((e) {
          final time = (e['time'] ?? '').toString();
          final name = (e['name'] ?? '').toString();
          final dose = (e['dose'] ?? '').toString();
          final status = (e['status'] ?? 'notTaken').toString();

          return pw.TableRow(
            children: [
              _cell(time),
              _cell(name),
              _cell(dose),
              _statusCell(status), // ✅ ovdje radimo kvadratić za skipped
            ],
          );
        }),
      ],
    );
  }

  /// Status cell:
  /// - taken: ✓ Uzeto
  /// - notTaken: – Nije uzeto
  /// - skipped: □ Preskočeno (mali kvadrat)
  static pw.Widget _statusCell(String status) {
    final isSkipped = status == 'skipped';
    final isTaken = status == 'taken';

    final symbol = isSkipped ? '□' : (isTaken ? '✓' : '–');
    final label = _statusLabel(status);

    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Row(
        children: [
          pw.Text(
            symbol,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: isTaken
                  ? PdfColors.green800
                  : (isSkipped ? PdfColors.grey700 : PdfColors.red800),
            ),
          ),
          pw.SizedBox(width: 6),
          pw.Expanded(
            child: pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
  }

  static pw.Widget _moodBlock(Map<String, dynamic> mood) {
    final emoji = (mood['emoji'] ?? '').toString().trim();
    final label = (mood['label'] ?? '').toString().trim();
    final note = (mood['note'] ?? '').toString().trim();

    final title = [
      if (emoji.isNotEmpty) emoji,
      if (label.isNotEmpty) label,
    ].join('  ');

    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            pw.Text(
              'Raspoloženje: $title',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
            ),
          if (note.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              note,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _dayStatusChip(TherapyCompletion c) {
    PdfColor bg = PdfColors.grey200;
    PdfColor fg = PdfColors.grey800;

    switch (c) {
      case TherapyCompletion.complete:
        bg = PdfColors.green100;
        fg = PdfColors.green800;
        break;
      case TherapyCompletion.partial:
        bg = PdfColors.orange100;
        fg = PdfColors.orange800;
        break;
      case TherapyCompletion.missed:
        bg = PdfColors.red100;
        fg = PdfColors.red800;
        break;
      case TherapyCompletion.skipped:
        bg = PdfColors.grey300;
        fg = PdfColors.grey800;
        break;
      case TherapyCompletion.none:
        bg = PdfColors.grey200;
        fg = PdfColors.grey700;
        break;
    }

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: pw.BorderRadius.circular(20),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Text(
        _completionShort(c),
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  // ---------------- TEKST HELPERS ----------------

  static pw.Widget _cellHeader(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(6),
    child: pw.Text(
      text,
      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
    ),
  );

  static pw.Widget _cell(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(6),
    child: pw.Text(text, style: const pw.TextStyle(fontSize: 10)),
  );

  static String _statusLabel(String status) {
    switch (status) {
      case 'taken':
        return 'Uzeto';
      case 'skipped':
        return 'Preskočeno';
      default:
        return 'Nije uzeto';
    }
  }

  static String _completionLabel(TherapyCompletion c) {
    switch (c) {
      case TherapyCompletion.complete:
        return 'Terapija u potpunosti uzeta';
      case TherapyCompletion.partial:
        return 'Terapija djelomično uzeta';
      case TherapyCompletion.missed:
        return 'Terapija nije uzeta';
      case TherapyCompletion.skipped:
        return 'Terapija preskočena';
      case TherapyCompletion.none:
        return 'Nema terapije';
    }
  }

  static String _completionShort(TherapyCompletion c) {
    switch (c) {
      case TherapyCompletion.complete:
        return 'Uzet(a)';
      case TherapyCompletion.partial:
        return 'Djelomično';
      case TherapyCompletion.missed:
        return 'Nije uzeto';
      case TherapyCompletion.skipped:
        return 'Preskočeno';
      case TherapyCompletion.none:
        return 'Nema';
    }
  }

  static String _formatDateHR(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm.${d.year}.';
  }
}
