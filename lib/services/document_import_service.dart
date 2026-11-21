import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:xml/xml.dart';

import '../core/enums.dart';
import '../data/models.dart';

class ImportedStudentDraft {
  String name;
  String email;
  String phone;
  String studentCode;
  Branch branch;
  String department;

  ImportedStudentDraft({
    required this.name,
    required this.email,
    this.phone = '',
    this.studentCode = '',
    this.branch = Branch.zayed,
    this.department = '',
  });

  bool get hasEmail => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());

  ImportedStudentDraft copyWith({
    String? name,
    String? email,
    String? phone,
    String? studentCode,
    Branch? branch,
    String? department,
  }) =>
      ImportedStudentDraft(
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        studentCode: studentCode ?? this.studentCode,
        branch: branch ?? this.branch,
        department: department ?? this.department,
      );
}

class ImportResult {
  final List<ImportedStudentDraft> students;
  final List<List<String>> table;
  final String fileName;

  const ImportResult({
    required this.students,
    required this.table,
    required this.fileName,
  });
}

class DocumentImportService {
  static const List<String> allowedExtensions = [
    'pdf',
    'docx',
    'xlsx',
    'xls',
    'csv',
    'txt',
  ];

  static Future<List<PlatformFile>> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      withData: true,
    );
    return result?.files.where((f) => f.bytes != null || f.path != null).toList() ?? const [];
  }

  static Future<Uint8List> _bytesOf(PlatformFile file) async {
    final bytes = file.bytes;
    if (bytes != null) return bytes;
    return File(file.path!).readAsBytes();
  }

  static Future<ImportResult> readFile(PlatformFile file) async {
    final bytes = await _bytesOf(file);
    final ext = (file.extension ?? '').toLowerCase();
    final table = switch (ext) {
      'xlsx' || 'xls' => readXlsx(bytes),
      'docx' => readDocx(bytes),
      'pdf' => readPdf(bytes),
      _ => readDelimited(utf8.decode(bytes, allowMalformed: true)),
    };
    return ImportResult(
      students: extractStudents(table),
      table: _trimEmptyRows(table),
      fileName: file.name,
    );
  }

  static List<List<String>> readXlsx(List<int> bytes) {
    final book = Excel.decodeBytes(bytes);
    final rows = <List<String>>[];
    for (final sheet in book.sheets.values) {
      for (final row in sheet.rows) {
        rows.add(row.map((c) => c?.value?.toString().trim() ?? '').toList());
      }
    }
    return _trimEmptyRows(rows);
  }

  static List<List<String>> readDocx(List<int> bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final document = archive.files
        .where((f) => f.name == 'word/document.xml')
        .map((f) => f.content as List<int>)
        .firstOrNull;
    if (document == null) return const [];
    final xmlDoc = XmlDocument.parse(utf8.decode(document));
    final rows = <List<String>>[];

    for (final tr in xmlDoc.findAllElements('w:tr')) {
      final row = <String>[];
      for (final tc in tr.findElements('w:tc')) {
        row.add(tc.findAllElements('w:t').map((e) => e.innerText).join().trim());
      }
      if (row.any((c) => c.isNotEmpty)) rows.add(row);
    }

    if (rows.isEmpty) {
      final paragraphs = xmlDoc
          .findAllElements('w:p')
          .map((p) => p.findAllElements('w:t').map((e) => e.innerText).join().trim())
          .where((s) => s.isNotEmpty)
          .toList();
      for (final paragraph in paragraphs) {
        rows.add(_splitLine(paragraph));
      }
    }
    return rows;
  }

  static List<List<String>> readPdf(List<int> bytes) {
    final document = PdfDocument(inputBytes: bytes);
    try {
      final text = PdfTextExtractor(document).extractText();
      return text
          .split(RegExp(r'\r?\n'))
          .map((line) => _splitLine(line))
          .where((row) => row.any((c) => c.isNotEmpty))
          .toList();
    } finally {
      document.dispose();
    }
  }

  static List<List<String>> readDelimited(String text) {
    return text
        .split(RegExp(r'\r?\n'))
        .map((line) => _splitLine(line))
        .where((row) => row.any((c) => c.isNotEmpty))
        .toList();
  }

  static List<String> _splitLine(String line) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) return const [];
    for (final delimiter in ['\t', '|', ';', ',', '،']) {
      if (trimmed.contains(delimiter)) {
        final parts = trimmed
            .split(delimiter)
            .map((p) => p.replaceAll('"', '').trim())
            .where((p) => p.isNotEmpty)
            .toList();
        if (parts.length > 1) return parts;
      }
    }
    return [trimmed];
  }

  static List<List<String>> _trimEmptyRows(List<List<String>> rows) {
    final cleaned = rows
        .map((r) => r.map((c) => c.trim()).toList())
        .where((r) => r.any((c) => c.isNotEmpty))
        .toList();
    while (cleaned.isNotEmpty && cleaned.last.every((c) => c.isEmpty)) {
      cleaned.removeLast();
    }
    return cleaned;
  }

  static int _columnIndex(List<String> header, List<String> keys) {
    for (var i = 0; i < header.length; i++) {
      final cell = header[i].toLowerCase().replaceAll(RegExp(r'[\s_\-:]+'), '');
      for (final key in keys) {
        if (cell.contains(key)) return i;
      }
    }
    return -1;
  }

  static Branch _branchFrom(String text) {
    final value = text.trim();
    if (value.contains('زايد') || value.toLowerCase().contains('zayed')) return Branch.zayed;
    if (value.contains('تجمع') || value.toLowerCase().contains('tagamo') || value.toLowerCase().contains('fifth')) {
      return Branch.tagamo3;
    }
    if (value.contains('كل') || value.toLowerCase().contains('both')) return Branch.both;
    return Branch.zayed;
  }

  static List<ImportedStudentDraft> extractStudents(List<List<String>> rows) {
    if (rows.isEmpty) return const [];
    final header = rows.first;
    final start = _columnIndex(header, ['name', 'الاسم', 'اسمالطالب', 'studentname']) >= 0 ? 1 : 0;
    final nameIdx = _columnIndex(header, ['name', 'الاسم', 'اسمالطالب', 'studentname']);
    final emailIdx = _columnIndex(header, ['email', 'البريد', 'ايميل']);
    final phoneIdx = _columnIndex(header, ['phone', 'الهاتف', 'الموبايل', 'تليفون', 'mobile']);
    final codeIdx = _columnIndex(header, ['code', 'id', 'الرقم', 'الكود', 'معر']);
    final branchIdx = _columnIndex(header, ['branch', 'الفرع']);
    final deptIdx = _columnIndex(header, ['dept', 'department', 'القسم', 'المادة']);

    final drafts = <ImportedStudentDraft>[];
    for (final row in rows.skip(start)) {
      String cell(int index) => index >= 0 && index < row.length ? row[index].trim() : '';

      var name = cell(nameIdx);
      var email = cell(emailIdx);
      var phone = cell(phoneIdx);

      if (nameIdx < 0) {
        final cells = row.where((c) => c.isNotEmpty).toList();
        if (cells.isEmpty) continue;
        name = cells.first;
        for (final value in cells.skip(1)) {
          if (RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
            email = value;
          } else if (RegExp(r'^[+\d\s\-()]{8,}$').hasMatch(value)) {
            phone = value;
          }
        }
      }
      if (name.isEmpty || name.length < 3) continue;
      if (email.isEmpty) email = _generatedEmail(name, drafts.length);

      drafts.add(ImportedStudentDraft(
        name: name,
        email: email,
        phone: phone,
        studentCode: cell(codeIdx),
        branch: _branchFrom(cell(branchIdx)),
        department: cell(deptIdx),
      ));
    }
    return drafts;
  }

  static String _generatedEmail(String name, int index) {
    final ascii = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .trim()
        .split(RegExp(r'\s+'))
        .join('.');
    if (ascii.isEmpty) return 'student${DateTime.now().year}${index + 1}@ci.edu.eg';
    return '$ascii${index + 1}@ci.edu.eg';
  }

  static String nextStudentCode(Set<String> existing, int index) {
    final year = DateTime.now().year;
    var number = index + 1;
    while (true) {
      final code = 'CI-$year-${number.toString().padLeft(4, '0')}';
      if (!existing.contains(code)) return code;
      number++;
    }
  }

  static AppUser toUser(ImportedStudentDraft draft, String userId, String code) => AppUser(
        id: userId,
        name: draft.name,
        nameEn: draft.name,
        email: draft.email,
        phone: draft.phone,
        role: AppRole.student,
        branch: draft.branch,
        department: draft.department.isEmpty ? 'عام' : draft.department,
        studentCode: code,
        academicNumber: code,
        joinedAt: DateTime.now(),
      );

  static String credentialsCsv(List<(AppUser, String)> accounts) {
    final buffer = StringBuffer('name,nameEn,email,password,studentCode,academicNumber,branch,department\n');
    for (final entry in accounts) {
      final u = entry.$1;
      final cells = [
        u.name,
        u.nameEn,
        u.email,
        entry.$2,
        u.studentCode ?? '',
        u.academicNumber ?? '',
        u.branch.label,
        u.department,
      ];
      buffer.writeln(cells.map((c) => '"${c.replaceAll('"', '""')}"').join(','));
    }
    return buffer.toString();
  }
}
