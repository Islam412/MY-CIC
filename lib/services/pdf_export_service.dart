import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/enums.dart';
import '../data/models.dart';
import 'media_store.dart';

class PdfExportService {
  static Future<void> download(StudyMaterial material) async {
    final encoded = material.fileBase64;
    if (encoded == null || encoded.isEmpty) {
      await downloadMaterial(material);
      return;
    }
    final bytes = await MediaStore.bytes(encoded);
    if (bytes == null) {
      await downloadMaterial(material);
      return;
    }
    final name = material.fileName?.trim().isEmpty ?? true ? '${material.title}.pdf' : material.fileName!.trim();
    await FilePicker.platform.saveFile(
      dialogTitle: 'حفظ الملف',
      fileName: name,
      bytes: bytes,
    );
  }

  static Future<void> downloadMaterial(StudyMaterial material) async {
    final fontData = await rootBundle.load('assets/fonts/Almarai-Regular.ttf');
    final font = pw.Font.ttf(fontData);
    final document = pw.Document();

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: font),
        build: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(color: PdfColors.blue900),
                child: pw.Row(children: [
                  pw.Expanded(child: pw.Text('My CIC', style: pw.TextStyle(color: PdfColors.white, fontSize: 18, fontWeight: pw.FontWeight.bold))),
                  pw.Text(material.type.label, style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
                ]),
              ),
              pw.SizedBox(height: 18),
              pw.Text(material.title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Text('المعهد الكندي — مصر', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
              pw.Divider(),
              pw.SizedBox(height: 10),
              ...material.description.split('\n').map(
                    (line) => pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 4),
                      child: pw.Text(line, style: const pw.TextStyle(fontSize: 11, lineSpacing: 4)),
                    ),
                  ),
              pw.Spacer(),
              pw.Divider(),
              pw.Text('تم التصدير من تطبيق My CIC', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
            ],
          ),
        ),
      ),
    );

    final bytes = await document.save();
    final safeName = material.title.replaceAll(RegExp(r'[^\w\u0600-\u06FF\- ]'), '').replaceAll(' ', '_');
    await FilePicker.platform.saveFile(
      dialogTitle: 'حفظ الملزمة',
      fileName: '$safeName.pdf',
      bytes: bytes,
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
  }
}
