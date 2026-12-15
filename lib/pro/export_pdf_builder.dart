import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/work_record.dart';

/// 生成简易月度 / 区间 PDF 工时报表（Pro）。
class ExportPdfBuilder {
  ExportPdfBuilder._();

  static Future<Uint8List> build({
    required List<WorkRecord> records,
    required DateTime start,
    required DateTime end,
    required String title,
    required String hoursLabel,
    required String overtimeLabel,
    required String incomeLabel,
  }) async {
    final doc = pw.Document();
    final dateFmt = DateFormat('yyyy-MM-dd');
    var totalHours = 0.0;
    var overtimeHours = 0.0;
    var income = 0.0;

    for (final r in records) {
      totalHours += r.duration / 60.0;
      overtimeHours += (r.overtimeDuration ?? 0) / 60.0;
      income += (r.normalWage ?? 0) + (r.overtimeWage ?? 0);
    }

    final sorted = List<WorkRecord>.from(records)
      ..sort((a, b) => a.date.compareTo(b.date));

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            '${dateFmt.format(start)} – ${dateFmt.format(end)}',
            style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 16),
          pw.Text('$hoursLabel: ${totalHours.toStringAsFixed(1)}'),
          pw.Text('$overtimeLabel: ${overtimeHours.toStringAsFixed(1)}'),
          pw.Text('$incomeLabel: ${income.toStringAsFixed(0)}'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: const ['Date', 'Hours', 'OT', 'Job'],
            data: [
              for (final r in sorted)
                [
                  dateFmt.format(r.date),
                  (r.duration / 60.0).toStringAsFixed(1),
                  ((r.overtimeDuration ?? 0) / 60.0).toStringAsFixed(1),
                  r.jobname ?? '',
                ],
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.normal,
              fontSize: 10,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration:
                const pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );

    return doc.save();
  }
}
