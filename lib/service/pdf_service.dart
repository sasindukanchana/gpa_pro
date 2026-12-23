import 'dart:typed_data';

import 'package:gpa_pro/models/semester.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

String _classOf(double gpa, int credits) {
  if (credits == 0) return 'No GPA yet';
  if (gpa >= 3.7) return 'First Class';
  if (gpa >= 3.3) return 'Second Class Upper';
  if (gpa >= 3.0) return 'Second Class Lower';
  if (gpa >= 2.0) return 'General Pass';
  return 'Below Pass';
}

pw.Widget _infoRow(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 90,
          child: pw.Text(
            label,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Expanded(child: pw.Text(value.isEmpty ? '-' : value)),
      ],
    ),
  );
}

pw.Widget _cell(String text, {bool header = false, pw.Alignment? align}) {
  return pw.Container(
    alignment: align ?? pw.Alignment.centerLeft,
    padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 11,
        fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
    ),
  );
}

pw.Widget _modulesTable(List<Module> modules) {
  return pw.Table(
    border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.5),
    columnWidths: {
      0: const pw.FlexColumnWidth(5),
      1: const pw.FlexColumnWidth(1.5),
      2: const pw.FlexColumnWidth(1.5),
    },
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey300),
        children: [
          _cell('Module', header: true),
          _cell('Credits', header: true, align: pw.Alignment.center),
          _cell('Result', header: true, align: pw.Alignment.center),
        ],
      ),
      ...modules.map(
        (m) => pw.TableRow(
          children: [
            _cell(m.name),
            _cell('${m.credits}', align: pw.Alignment.center),
            _cell(m.grade, align: pw.Alignment.center),
          ],
        ),
      ),
    ],
  );
}

Future<Uint8List> buildGpaPdf({
  required Map<String, dynamic>? profile,
  required List<Semester> semesters,
}) async {
  final doc = pw.Document();
  final summary = GpaSummary.from(semesters);

  final name = profile?['name'] as String? ?? '';
  final email = profile?['email'] as String? ?? '';
  final university = profile?['university'] as String? ?? '';
  final degree = profile?['degree'] as String? ?? '';

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) => [
        pw.Text(
          'GPAPRO - Academic Report',
          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 16),
        _infoRow('Name', name),
        _infoRow('Email', email),
        _infoRow('University', university),
        _infoRow('Degree', degree),
        pw.SizedBox(height: 8),
        pw.Divider(),
        pw.SizedBox(height: 8),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Overall GPA: ${summary.gpa.toStringAsFixed(2)}',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              _classOf(summary.gpa, summary.totalCredits),
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Total Credits: ${summary.totalCredits}    '
          'Total Modules: ${summary.totalModules}',
        ),
        pw.SizedBox(height: 20),
        for (final s in semesters) ...[
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                s.name,
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'GPA: ${s.gpa.toStringAsFixed(2)}   Credits: ${s.totalCredits}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          if (s.modules.isEmpty)
            pw.Text('No modules added.')
          else
            _modulesTable(s.modules),
          pw.SizedBox(height: 18),
        ],
      ],
    ),
  );

  return doc.save();
}
