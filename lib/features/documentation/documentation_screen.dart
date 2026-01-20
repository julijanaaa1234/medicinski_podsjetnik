import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';
import 'package:printing/printing.dart';
import '../../core/pdf/pdf_service.dart';
import 'dart:typed_data';

class DocumentationScreen extends StatefulWidget {
  const DocumentationScreen({super.key});

  @override
  State<DocumentationScreen> createState() => _DocumentationScreenState();
}

class _DocumentationScreenState extends State<DocumentationScreen> {
  bool _enabled = true;
  int _periodDays = 14;
  bool _infoExpanded = false;

  Future<void> _onPreview() async {
    try {
      _showLoading('Generiram dokumentaciju…');

      final Uint8List bytes = await PdfService.buildTherapyReport(
        periodDays: _periodDays,
      );

      if (mounted) Navigator.pop(context);

      await Printing.layoutPdf(
        onLayout: (format) async => bytes,
        name: 'Evidencija_terapije.pdf',
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError(e);
    }
  }

  Future<void> _onShare() async {
    try {
      _showLoading('Pripremam dokument…');

      final bytes = await PdfService.buildTherapyReport(
        periodDays: _periodDays,
      );

      if (mounted) Navigator.pop(context);

      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Evidencija_terapije.pdf',
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError(e);
    }
  }

  void _showLoading(String text) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }

  void _showError(Object e) {
    final msg = e is StateError
        ? e.message
        : 'Došlo je do greške. Pokušaj ponovno.';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Dokumentacija'),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('U redu'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _enabled = StorageService().documentationEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dokumentacija')),
      backgroundColor: AppColors.bgLight,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Uvodna kartica
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Evidencija terapije (PDF)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Izradite PDF evidenciju uzimanja lijekova i raspoloženja '
                    '(ako je uneseno). Dokument nije liječnički nalaz.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Toggle
            _Card(
              child: SwitchListTile(
                title: const Text('Uključi evidenciju (PDF)'),
                subtitle: const Text('Ako je isključeno, PDF se ne izrađuje.'),
                value: _enabled,
                onChanged: (v) async {
                  setState(() => _enabled = v);
                  await StorageService().setDocumentationEnabled(v);
                },
              ),
            ),

            const SizedBox(height: 16),

            // Period + gumbi
            Opacity(
              opacity: _enabled ? 1 : 0.5,
              child: IgnorePointer(
                ignoring: !_enabled,
                child: _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Period izvještaja',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      DropdownButton<int>(
                        value: _periodDays,
                        items: const [
                          DropdownMenuItem(value: 7, child: Text('7 dana')),
                          DropdownMenuItem(value: 14, child: Text('14 dana')),
                          DropdownMenuItem(value: 30, child: Text('30 dana')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() => _periodDays = v);
                        },
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _onShare,
                          child: const Text('Spremi / Podijeli PDF'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _onShare,
                          child: const Text('Podijeli / Spremi PDF'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Accordion
            _Card(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Što je dokumentacija?'),
                    trailing: Icon(
                      _infoExpanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.textMuted,
                    ),
                    onTap: () => setState(() => _infoExpanded = !_infoExpanded),
                  ),
                  if (_infoExpanded)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Evidencija se temelji na korisnikovim unosima u aplikaciji. '
                        'Prikazuje uzimanje terapije i raspoloženje (ako je uneseno). '
                        'Nije liječnički nalaz niti zamjena za medicinsku dokumentaciju.',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
